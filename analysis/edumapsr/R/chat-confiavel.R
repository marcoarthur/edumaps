# R/chat-confiavel.R
#
# A resposta confiável do Assistente do Censo (#1095, rodada AC). Três
# defesas em volta da conversa com o modelo, nenhuma no lugar dele:
#
#   1. todas as consultas da resposta ficam registradas (a conferência mostra
#      cada uma, não só a última: na rodada, a última era um `LIMIT 1` sem
#      filtro e não sustentava o IDEB redigido);
#   2. o IDEB da escola e da rede sai de uma ferramenta pronta, com a mesma
#      fonte dos painéis (o oficial do INEP para a rede, #925), não do SQL
#      livre; `SELECT *` é recusado (237 colunas, minutos de modelo) e a
#      ferramenta `colunas` diz o que existe;
#   3. depois da redação, os números do texto são conferidos contra os
#      resultados das consultas; o que não aparece em nenhum vira o aviso
#      `numeros_sem_fonte`. Texto vazio com resultado na mão vira um resumo
#      curto do resultado (`redacao = "resumo"`) ou, sem ele, `"vazia"`.

#' A consulta pede todas as colunas (`SELECT *` ou `t.*`)?
#'
#' `count(*)` não conta. A segurança continua no [chat_validate_sql()] e nos
#' grants; isto só poupa o modelo de ler centenas de colunas.
#' @keywords internal
chat_select_estrela <- function(sql) {
  sql <- sql %||% ""
  grepl("(?i)\\bselect[[:space:]]+(distinct[[:space:]]+)?([a-z_][a-z0-9_]*\\.)?\\*", sql, perl = TRUE) ||
    grepl("(?i),[[:space:]]*([a-z_][a-z0-9_]*\\.)?\\*[[:space:]]*(,|from\\b)", sql, perl = TRUE)
}

#' Registra uma consulta no estado da conversa
#'
#' Guarda a lista de todas (`estado$consultas`: sql, linhas, origem) e os
#' resultados (para a conferência dos números), e mantém `sql`, `resultado`
#' e `origem` da última, como antes. `pronta` marca a consulta de uma
#' ferramenta pronta (#1100: com todas prontas, a conferência dos números
#' também confere os inteiros pequenos).
#' @keywords internal
chat_registrar_consulta <- function(estado, sql, res, origem = chat_origem(sql), pronta = FALSE) {
  estado$consultas <- c(estado$consultas %||% list(), list(list(
    sql = sql, linhas = nrow(res), origem = as.list(origem), pronta = isTRUE(pronta)
  )))
  estado$resultados <- c(estado$resultados %||% list(), list(res))
  estado$sql <- sql
  estado$resultado <- res
  estado$origem <- unique(c(estado$origem %||% character(), origem))
  invisible(estado)
}

#' Guarda o texto de uma ferramenta pronta (#1108)
#'
#' Se o modelo não redige, o resumo parte do texto das ferramentas prontas, e
#' não da última tabela registrada: a `escola` registra cinco consultas, e a
#' última (a infraestrutura) virava o resumo de uma pergunta de professores.
#' @keywords internal
chat_guardar_texto <- function(estado, txt) {
  estado$textos_prontos <- c(estado$textos_prontos %||% character(), txt)
  txt
}

#' Os números de um texto em PT-BR
#'
#' Devolve um data.frame com `texto` (como está escrito) e `valor`
#' (numérico) e `passo` (meia unidade da última casa escrita: 5,34 -> 0,005;
#' 226 -> 0,5). Lê "6.972,40", "8 784" (espaço, inclusive o fino), "5,3" e
#' "226". Fica de fora: o número seguido de "%" (percentual calculado), o ano
#' (1990 a 2040, inteiro), o inteiro até 10 (contagens que vêm da pergunta:
#' "as 5 escolas") e o código de 7 ou mais dígitos sem separador (o INEP, o
#' IBGE). Com `pequenos = TRUE` (#1100), os inteiros até 10 também entram:
#' a resposta só de ferramentas prontas, de poucas colunas ("2 professores
#' sem licenciatura" com 0 no resultado).
#' @keywords internal
chat_numeros_texto <- function(texto, pequenos = FALSE) {
  vazio <- data.frame(texto = character(), valor = numeric(), passo = numeric())
  texto <- paste(texto %||% "", collapse = " ")
  if (!nzchar(texto)) return(vazio)
  # espaços de milhar: o comum, o não separável e o fino
  t <- gsub("(\\d)[ \u00a0\u202f](?=\\d{3}(\\D|$))", "\\1", texto, perl = TRUE)
  # o "%" entra no casamento (e o número sai depois): posição em caractere
  # não é confiável fora de um locale UTF-8
  # o ordinal ("1ª", "2º") é posição, não número (#1105)
  re <- "(?<![\\w.,])(?:\\d{1,3}(?:\\.\\d{3})+(?:,\\d+)?|\\d+(?:,\\d+)?)(?![\\w\u00aa\u00ba\u00b0])(?:\\s?%)?"
  achados <- regmatches(t, gregexpr(re, t, perl = TRUE))[[1]]
  if (!length(achados)) return(vazio)
  pct <- grepl("%$", achados)
  achados <- trimws(sub("\\s?%$", "", achados))
  sem_milhar <- gsub(".", "", achados, fixed = TRUE)
  valor <- as.numeric(sub(",", ".", sem_milhar, fixed = TRUE))
  casas <- ifelse(grepl(",", achados), nchar(sub("^[^,]*,", "", achados)), 0)
  passo <- 0.5 * 10^(-casas)
  ano <- casas == 0 & valor >= 1990 & valor <= 2040
  pequeno <- if (isTRUE(pequenos)) rep(FALSE, length(valor)) else casas == 0 & valor <= 10
  # código (INEP, IBGE): inteiro de 7 ou mais dígitos escrito sem separador
  codigo <- casas == 0 & !grepl(".", achados, fixed = TRUE) & nchar(achados) >= 7
  ok <- !pct & !ano & !pequeno & !codigo & !is.na(valor)
  data.frame(texto = achados[ok], valor = valor[ok], passo = passo[ok])
}

#' As somas e as diferenças de dois valores de uma consulta pequena (#1110)
#'
#' Rodada AG: o aviso marcava somas certas que o modelo faz com dois valores
#' da mesma consulta (pretos + pardos, creche + pré-escola, EJA + educação
#' especial) e a diferença entre duas linhas da série da escola (715 → 689),
#' quando o conjunto de todas as consultas passava de 60 valores. Os pares
#' ficam dentro de cada consulta, só nas de até `limite` valores e sem os
#' anos: com mais valores, as somas casariam com quase todo número inventado.
#' @param res data.frame de uma consulta.
#' @param limite máximo de valores distintos da consulta.
#' @keywords internal
chat_pares_consulta <- function(res, limite = 30) {
  num <- unlist(lapply(res, function(col) if (is.numeric(col)) as.numeric(col[!is.na(col)]) else NULL), use.names = FALSE)
  num <- unique(num[!(num == round(num) & num >= 1990 & num <= 2040)])
  if (length(num) < 2 || length(num) > limite) return(numeric())
  soma <- outer(num, num, "+"); dif <- abs(outer(num, num, "-"))
  unique(c(soma[upper.tri(soma)], dif[upper.tri(dif)]))
}

#' Os valores numéricos dos resultados (a soma de cada coluna, as somas e as
#' diferenças de dois valores de cada consulta pequena e, nos pequenos, a
#' diferença entre dois valores de todas)
#' @keywords internal
chat_valores_resultados <- function(resultados) {
  vals <- numeric()
  for (res in resultados %||% list()) {
    if (is.null(res) || !is.data.frame(res) || !nrow(res)) next
    for (col in res) {
      # os números dentro dos textos ("EMEF 25 de Julho"), para o nome de uma
      # escola não virar um número sem fonte (#1101)
      if (is.character(col) || is.factor(col)) {
        txt <- unique(as.character(col[!is.na(col)]))
        if (length(txt) && length(txt) <= 2000) {
          vals <- c(vals, chat_numeros_texto(paste(txt, collapse = " ; "), pequenos = TRUE)$valor)
        }
      }
      v <- suppressWarnings(as.numeric(if (is.factor(col)) as.character(col) else col))
      v <- v[!is.na(v)]
      if (length(v)) vals <- c(vals, v, if (length(v) > 1) sum(v))
    }
    vals <- c(vals, chat_pares_consulta(res))
  }
  vals <- unique(vals)
  # as diferenças entre dois valores ("+0,6 em relação à rede", "−10 alunos"),
  # só em resultados pequenos (a ferramenta pronta, a série)
  if (length(vals) > 1 && length(vals) <= 60) {
    vals <- unique(c(vals, abs(as.vector(outer(vals, vals, "-")))))
  }
  vals
}

#' Os números da resposta que não aparecem em nenhum resultado
#'
#' Compara cada número do texto com os valores das consultas, com a
#' tolerância do arredondamento escrito (5,34 casa com 5,3412; 6,4 com
#' 6,43). Também vale o mesmo valor em percentual de proporção (0,934 -> 93,4
#' não entra: percentuais já ficam fora) e os números da própria pergunta.
#' @param resposta o texto redigido.
#' @param resultados lista de data.frames (todas as consultas).
#' @param pergunta a pergunta (os números dela não são conferidos).
#' @param pequenos conferir também os inteiros até 10 (só ferramentas prontas).
#' @return vetor de caracteres, como escritos no texto, sem repetição.
#' @keywords internal
chat_numeros_sem_fonte <- function(resposta, resultados, pergunta = "", pequenos = FALSE) {
  nums <- chat_numeros_texto(resposta, pequenos = pequenos)
  if (!nrow(nums)) return(character())
  vals <- chat_valores_resultados(resultados)
  da_pergunta <- chat_numeros_texto(pergunta, pequenos = pequenos)$valor
  soltos <- vapply(seq_len(nrow(nums)), function(i) {
    x <- nums$valor[[i]]; tol <- nums$passo[[i]] + 1e-9
    if (any(abs(da_pergunta - x) < 1e-9)) return(FALSE)
    !any(abs(vals - x) <= tol)
  }, logical(1))
  unique(nums$texto[soltos])
}

#' O texto da resposta está vazio?
#' @keywords internal
chat_texto_vazio <- function(x) {
  x <- paste(x %||% "", collapse = "")
  !nzchar(trimws(x))
}

#' O modelo local raciocina ("thinking")? (#1095)
#'
#' Ligado por padrão; `EDUMAPS_CHAT_RACIOCINIO=0` desliga no Ollama (como nas
#' diretrizes do PDDE). A medição está no PR da #1095.
#' @keywords internal
chat_raciocinio <- function() {
  !(Sys.getenv("EDUMAPS_CHAT_RACIOCINIO", "1") %in% c("0", "false", "nao", "não"))
}

#' O SQL da ferramenta `ideb` (a escola, a rede oficial e a média)
#'
#' Três blocos, todos na **edição mais recente** do IDEB (#1100: antes, a
#' última nota de cada etapa, de qualquer ano; o 3,8 de 2009 de uma escola
#' que só tem anos finais saiu como de 2025). As etapas sem nota nessa edição
#' vêm de [chat_ideb_antigas_sql()], sem o número. Os blocos: a escola (`clean.ideb_notas_escolas`), o IDEB oficial do INEP das redes
#' municipal e estadual do município (`clean.ideb_redes`, o dos painéis,
#' #925) e a média simples das escolas de cada rede, dita como média.
#' @param cod_inep INEP da escola ou NULL.
#' @param cod_municipio código IBGE do município (7 dígitos).
#' @keywords internal
chat_ideb_sql <- function(cod_inep, cod_municipio) {
  mun <- as.integer(cod_municipio)
  etapa <- "CASE etapa WHEN 'fundamental_i' THEN 'anos iniciais' WHEN 'fundamental_ii' THEN 'anos finais' WHEN 'ensino_medio' THEN 'ensino médio' ELSE etapa END"
  blocos <- character()
  if (!is.null(cod_inep) && grepl("^\\d{8}$", as.character(cod_inep))) {
    blocos <- c(blocos, sprintf(paste(
      "SELECT 'a escola' AS quem, lower(rede) AS rede, %s AS etapa, ano, round(ideb_observado, 1) AS ideb, NULL::int AS escolas,",
      "round(nota_matematica, 2) AS matematica, round(nota_portugues, 2) AS portugues, round(100 * indicador_rendimento, 1) AS aprovacao",
      "FROM clean.ideb_notas_escolas e WHERE id_escola = %s AND ideb_observado IS NOT NULL",
      "AND ano = (SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)"
    ), etapa, as.character(cod_inep)))
  }
  blocos <- c(blocos,
    sprintf(paste(
      "SELECT 'a rede (IDEB oficial do INEP)' AS quem, rede, %s AS etapa, ano, round(ideb_observado, 1) AS ideb, NULL::int AS escolas,",
      "round(nota_matematica, 2) AS matematica, round(nota_portugues, 2) AS portugues, round(100 * indicador_rendimento, 1) AS aprovacao",
      "FROM clean.ideb_redes r WHERE codigo_ibge = %d AND rede IN ('municipal', 'estadual') AND ideb_observado IS NOT NULL",
      "AND ano = (SELECT max(ano) FROM clean.ideb_redes WHERE ideb_observado IS NOT NULL)"
    ), etapa, mun),
    sprintf(paste(
      "SELECT 'a média das escolas da rede' AS quem, lower(rede) AS rede, %s AS etapa, ano, round(avg(ideb_observado), 1) AS ideb, count(*)::int AS escolas,",
      "NULL::numeric AS matematica, NULL::numeric AS portugues, NULL::numeric AS aprovacao",
      "FROM clean.ideb_notas_escolas e WHERE co_municipio = %d AND rede IN ('Municipal', 'Estadual') AND ideb_observado IS NOT NULL",
      "AND ano = (SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)",
      "GROUP BY rede, etapa, ano"
    ), etapa, mun)
  )
  paste(paste0("(", blocos, ")"), collapse = " UNION ALL ")
}

#' As etapas da escola e da rede sem nota na edição mais recente (#1100)
#'
#' Quem, a etapa e o ano da última nota, **sem o número**: a ferramenta diz
#' "sem nota nesta edição (a última é de 2009)", e o modelo não tem um valor
#' antigo para pôr na tabela da edição atual.
#' @inheritParams chat_ideb_sql
#' @keywords internal
chat_ideb_antigas_sql <- function(cod_inep, cod_municipio) {
  mun <- as.integer(cod_municipio)
  etapa <- "CASE etapa WHEN 'fundamental_i' THEN 'anos iniciais' WHEN 'fundamental_ii' THEN 'anos finais' WHEN 'ensino_medio' THEN 'ensino médio' ELSE etapa END"
  ed_esc <- "(SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)"
  ed_rede <- "(SELECT max(ano) FROM clean.ideb_redes WHERE ideb_observado IS NOT NULL)"
  blocos <- character()
  if (!is.null(cod_inep) && grepl("^\\d{8}$", as.character(cod_inep))) {
    blocos <- c(blocos, sprintf(paste(
      "SELECT 'a escola' AS quem, %s AS etapa, max(ano) AS ultimo_ano, %s AS edicao",
      "FROM clean.ideb_notas_escolas WHERE id_escola = %s AND ideb_observado IS NOT NULL",
      "GROUP BY etapa HAVING max(ano) < %s"
    ), etapa, ed_esc, as.character(cod_inep), ed_esc))
  }
  blocos <- c(blocos, sprintf(paste(
    "SELECT 'a rede ' || rede || ' (IDEB oficial do INEP)' AS quem, %s AS etapa, max(ano) AS ultimo_ano, %s AS edicao",
    "FROM clean.ideb_redes WHERE codigo_ibge = %d AND rede IN ('municipal', 'estadual') AND ideb_observado IS NOT NULL",
    "GROUP BY rede, etapa HAVING max(ano) < %s"
  ), etapa, ed_rede, mun, ed_rede))
  paste(paste0("(", blocos, ")"), collapse = " UNION ALL ")
}

#' As linhas do IDEB em frases prontas (#1100)
#'
#' Uma frase por linha, com quem, a rede, a etapa e o ano juntos: lendo o
#' JSON, o modelo local trocava a etapa e a rede de linha ("a escola, ensino
#' médio 4,4" para uma escola só de anos finais).
#' @keywords internal
chat_ideb_linhas <- function(res) {
  if (is.null(res) || !NROW(res)) return("Nenhum IDEB na edição mais recente para este escopo.")
  num <- formatC(as.numeric(res$ideb), format = "f", digits = 1, decimal.mark = ",")
  quem <- ifelse(grepl("^a rede", res$quem), sprintf("a rede %s (IDEB oficial do INEP)", res$rede),
          ifelse(grepl("^a média", res$quem),
                 sprintf("a média das %s escolas da rede %s (não é o IDEB oficial)", res$escolas, res$rede),
                 sprintf("a escola do gestor (rede %s)", res$rede)))
  # #1108: as notas do SAEB e a aprovação (o rendimento do IDEB) na mesma frase
  f2 <- function(x) formatC(as.numeric(x), format = "f", digits = 2, decimal.mark = ",")
  saeb <- if (all(c("matematica", "portugues") %in% names(res))) {
    ifelse(is.na(res$matematica) | is.na(res$portugues), "",
           sprintf("; notas do SAEB: matemática %s e português %s", f2(res$matematica), f2(res$portugues)))
  } else ""
  aprov <- if ("aprovacao" %in% names(res)) {
    ifelse(is.na(res$aprovacao), "", sprintf("; aprovação (rendimento do IDEB) %s%%",
      formatC(as.numeric(res$aprovacao), format = "f", digits = 1, decimal.mark = ",")))
  } else ""
  paste0("IDEB NA EDIÇÃO MAIS RECENTE (copie cada linha como está; as notas do SAEB são da mesma edição):\n",
         paste(sprintf("- %s, %s, %s: IDEB %s%s%s", quem, res$etapa, res$ano, num, saeb, aprov), collapse = "\n"))
}

#' A escola diante do IDEB oficial da rede, etapa por etapa (#1108)
#'
#' Rodada AG: em "a minha escola está abaixo da rede?", o modelo comparou só
#' os anos iniciais e deixou os finais de fora, embora as duas linhas
#' estivessem no resultado. A comparação vem pronta, com todas as etapas.
#' @param res data.frame da consulta de [chat_ideb_sql()].
#' @return lista com `texto` ("" sem escola) e `contagens` (as diferenças).
#' @keywords internal
chat_ideb_comparacao <- function(res) {
  vazio <- list(texto = "", contagens = data.frame())
  if (is.null(res) || !NROW(res)) return(vazio)
  esc <- res[res$quem == "a escola", , drop = FALSE]
  rede <- res[grepl("^a rede", res$quem), , drop = FALSE]
  if (!NROW(esc) || !NROW(rede)) return(vazio)
  fmt <- function(x) formatC(as.numeric(x), format = "f", digits = 1, decimal.mark = ",")
  linhas <- character(); difs <- numeric()
  for (k in seq_len(nrow(esc))) {
    r <- rede[rede$rede == esc$rede[k] & rede$etapa == esc$etapa[k], , drop = FALSE]
    if (!NROW(r)) next
    d <- round(as.numeric(esc$ideb[k]) - as.numeric(r$ideb[1]), 1)
    pos <- if (d < 0) sprintf("ABAIXO da rede (%s ponto a menos)", fmt(-d)) else
           if (d > 0) sprintf("ACIMA da rede (%s ponto a mais)", fmt(d)) else "IGUAL à rede"
    linhas <- c(linhas, sprintf("- %s: a escola %s, a rede %s (IDEB oficial): %s", esc$etapa[k], fmt(esc$ideb[k]), fmt(r$ideb[1]), pos))
    difs <- c(difs, abs(d))
  }
  if (!length(linhas)) return(vazio)
  list(texto = paste0("A ESCOLA DIANTE DA REDE, EM TODAS AS ETAPAS DA ESCOLA (cite todas):\n", paste(linhas, collapse = "\n"), "\n"),
       contagens = data.frame(diferenca_ideb = difs))
}

#' O aviso das etapas sem nota na edição mais recente
#' @keywords internal
chat_ideb_aviso_antigas <- function(antigas) {
  if (is.null(antigas) || !NROW(antigas)) return("")
  linhas <- sprintf("- %s, %s: sem IDEB na edição %s (a última nota é de %s).",
                    antigas$quem, antigas$etapa, antigas$edicao, antigas$ultimo_ano)
  paste0(
    "SEM NOTA NA EDIÇÃO MAIS RECENTE (diga isso com estas palavras; NÃO ponha número de outra edição ",
    "nem compare esta etapa):\n", paste(linhas, collapse = "\n"), "\n"
  )
}

#' Ferramenta `ideb`: o IDEB da escola e da rede, com a fonte dos painéis
#'
#' Sem argumento, o município e a escola do gestor. Com outro município, só
#' a rede dele (a escola é a do gestor).
#' @keywords internal
chat_tool_ideb <- function(con, contexto, estado) {
  contexto <- contexto %||% list()
  ellmer::tool(
    function(co_municipio = NULL) {
      mun_ctx <- contexto$cod_municipio
      mun <- if (!is.null(co_municipio) && !is.na(co_municipio) && nzchar(as.character(co_municipio))) co_municipio else mun_ctx
      if (is.null(mun) || !grepl("^\\d{7}$", as.character(mun))) {
        return("Sem município: informe o co_municipio (7 dígitos).")
      }
      inep <- if (identical(as.character(mun), as.character(mun_ctx))) contexto$cod_inep else NULL
      sql <- chat_ideb_sql(inep, mun)
      res <- tryCatch(DBI::dbGetQuery(con, sql), error = function(e) e)
      if (inherits(res, "error")) return(paste("ERRO DE BANCO:", conditionMessage(res)))
      chat_registrar_consulta(estado, sql, res, c("clean.ideb_notas_escolas", "clean.ideb_redes"), pronta = TRUE)
      antigas <- tryCatch(DBI::dbGetQuery(con, chat_ideb_antigas_sql(inep, mun)), error = function(e) NULL)
      comp <- chat_ideb_comparacao(res)
      if (NROW(comp$contagens)) estado$resultados <- c(estado$resultados, list(comp$contagens))
      txt <- paste0(
        "IDEB, só a edição mais recente. 'a rede (IDEB oficial do INEP)' é o IDEB da rede; ",
        "'a média das escolas' é outra conta: diga qual é qual. Diga o ano.\n",
        chat_ideb_aviso_antigas(antigas),
        comp$texto,
        chat_ideb_linhas(res)
      )
      chat_guardar_texto(estado, txt)
    },
    paste(
      "O IDEB da escola do gestor e o da rede do município (o oficial do INEP e a média das escolas), na edição mais recente,",
      "com as notas do SAEB (matemática e português) e a aprovação de cada etapa.",
      "Use SEMPRE para perguntas de IDEB, SAEB, notas de matemática ou português e aprovação da escola, da rede ou do",
      "município, em vez de run_sql."
    ),
    arguments = list(co_municipio = ellmer::type_string(
      "Código IBGE de 7 dígitos de outro município; vazio = o do gestor", required = FALSE
    ))
  )
}

#' Ferramenta `colunas`: as colunas de uma tabela do dicionário
#' @keywords internal
chat_tool_colunas <- function(con, glossario) {
  ellmer::tool(
    function(tabela) {
      tabela <- tolower(trimws(tabela %||% ""))
      if (!(tabela %in% chat_tabelas_permitidas(glossario))) {
        return(sprintf("Tabela fora do dicionário: %s.", tabela))
      }
      partes <- strsplit(tabela, ".", fixed = TRUE)[[1]]
      cols <- tryCatch(DBI::dbGetQuery(con, paste(
        "SELECT column_name FROM information_schema.columns",
        "WHERE table_schema = $1 AND table_name = $2 ORDER BY ordinal_position"
      ), params = list(partes[[1]], partes[[2]]))$column_name, error = function(e) character())
      if (!length(cols)) return(sprintf("Sem colunas visíveis em %s.", tabela))
      paste0("Colunas de ", tabela, ": ", paste(cols, collapse = ", "),
             ". Selecione só as que a pergunta pede (nunca SELECT *).")
    },
    "Lista as colunas de uma tabela do dicionário. Use quando a coluna de que precisa não está no dicionário, em vez de SELECT *.",
    arguments = list(tabela = ellmer::type_string("A tabela, com o schema (ex.: clean.censo_matriculas)"))
  )
}

#' Todas as consultas vieram de ferramentas prontas? (#1100)
#' @keywords internal
chat_so_prontas <- function(consultas) {
  length(consultas) > 0 && all(vapply(consultas, function(c) isTRUE(c$pronta), logical(1)))
}

#' A conversa com o modelo, devolvendo o texto (vazio vira "")
#' @keywords internal
chat_conversar <- function(chat, pergunta) {
  paste(as.character(chat$chat(pergunta, echo = "none")), collapse = "")
}

#' Fecha a resposta: o resumo quando o texto veio vazio, a conferência dos
#' números e a lista das consultas (#1095)
#'
#' @param out a lista de [chat_run()] ou [chat_run_single()].
#' @param estado o estado da conversa (consultas e resultados).
#' @param resumir função (pergunta, sql, resultado, cfg) -> texto; injetável.
#' @keywords internal
chat_fechar <- function(out, estado, pergunta, cfg, resumir = chat_resumir) {
  redacao <- "modelo"
  prontos <- estado$textos_prontos %||% character()
  if (chat_texto_vazio(out$resposta) && (length(prontos) || (!is.null(out$resultado) && NROW(out$resultado) > 0))) {
    # #1108: com ferramenta pronta, o resumo parte do texto dela (as frases),
    # não da última tabela registrada
    base <- if (length(prontos)) {
      list(sql = "(ferramentas prontas)", res = data.frame(linha = unlist(strsplit(prontos, "\n", fixed = TRUE))))
    } else list(sql = out$sql, res = out$resultado)
    texto <- tryCatch(
      paste(as.character(resumir(pergunta, base$sql, base$res, cfg)), collapse = ""),
      error = function(e) ""
    )
    if (chat_texto_vazio(texto)) {
      redacao <- "vazia"
    } else {
      out$resposta <- texto
      redacao <- "resumo"
    }
  } else if (chat_texto_vazio(out$resposta)) {
    redacao <- "vazia"
  }
  out$redacao <- redacao
  out$consultas <- estado$consultas %||% list()
  out$numeros_sem_fonte <- if (redacao == "vazia") character() else
    chat_numeros_sem_fonte(out$resposta, estado$resultados %||% list(), pergunta,
                           pequenos = chat_so_prontas(out$consultas))
  out
}

#' O SQL da ferramenta `escola`: matrículas por etapa (a série) e professores
#'
#' Duas consultas pequenas e filtradas na escola, com rótulos legíveis: as
#' matrículas de cada edição da série (`clean.censo_matriculas_serie`, a do
#' painel; só as etapas com matrícula e o total) e os professores da edição
#' mais recente, com a formação (`clean.censo_docentes`). Pequenas de
#' propósito: com centenas de colunas, o modelo errava a coluna e o número
#' errado casava com alguma outra (rodada AC, medição da #1095).
#' @param cod_inep INEP da escola (8 dígitos).
#' @return lista com `matriculas` e `professores` (SQL).
#' @keywords internal
chat_escola_sql <- function(cod_inep) {
  inep <- as.character(cod_inep)
  stopifnot(grepl("^\\d{8}$", inep))
  list(
    matriculas = sprintf(paste(
      "SELECT s.nu_ano_censo AS ano, e.etapa, e.matriculas FROM clean.censo_matriculas_serie s",
      "CROSS JOIN LATERAL (VALUES (0, 'total (educação básica)', s.qt_mat_bas), (1, 'creche', s.qt_mat_inf_cre),",
      "(2, 'pré-escola', s.qt_mat_inf_pre), (3, 'anos iniciais do fundamental', s.qt_mat_fund_ai),",
      "(4, 'anos finais do fundamental', s.qt_mat_fund_af), (5, 'ensino médio', s.qt_mat_med),",
      "(6, 'EJA', s.qt_mat_eja), (7, 'educação especial', s.qt_mat_esp), (8, 'educação profissional', s.qt_mat_prof))",
      "AS e(ordem, etapa, matriculas)",
      "WHERE s.co_entidade = %s AND (e.matriculas > 0 OR e.ordem = 0) ORDER BY s.nu_ano_censo DESC, e.ordem"
    ), inep),
    professores = sprintf(paste(
      "SELECT nu_ano_censo AS ano, qt_doc_bas AS professores, qt_doc_bas_esco_sup_grad AS com_curso_superior,",
      "qt_doc_bas_esco_sup_grad_licen AS com_licenciatura,",
      "coalesce(qt_doc_bas_esco_ef, 0) + coalesce(qt_doc_bas_esco_em, 0) AS sem_curso_superior,",
      "qt_doc_bas_esco_sup_pos_espec AS com_especializacao, qt_doc_bas_esco_sup_pos_mestra AS com_mestrado,",
      "qt_doc_bas_esco_sup_pos_douto AS com_doutorado",
      "FROM clean.censo_docentes WHERE co_entidade = %s",
      "AND nu_ano_censo = (SELECT max(nu_ano_censo) FROM clean.censo_docentes WHERE co_entidade = %s)"
    ), inep, inep)
  )
}

#' Os itens de infraestrutura da ferramenta `escola` (#1104)
#'
#' Coluna de `clean.censo_escolas` e o rótulo que vai na frase. A biblioteca e
#' a sala de leitura são itens separados no Censo (rodada AF: a escola sem
#' biblioteca e com sala de leitura saía só "sem biblioteca").
#' @keywords internal
chat_escola_infra_itens <- c(
  in_biblioteca = "biblioteca", in_sala_leitura = "sala de leitura",
  in_laboratorio_informatica = "laboratório de informática", in_laboratorio_ciencias = "laboratório de ciências",
  in_quadra_esportes = "quadra de esportes", in_quadra_esportes_coberta = "quadra coberta",
  in_internet = "internet", in_internet_alunos = "internet para uso dos alunos", in_banda_larga = "banda larga",
  in_banheiro_pne = "banheiro acessível a pessoas com deficiência",
  in_sala_atendimento_especial = "sala de atendimento educacional especializado (AEE)",
  in_refeitorio = "refeitório", in_cozinha = "cozinha", in_patio_coberto = "pátio coberto",
  in_parque_infantil = "parque infantil", in_auditorio = "auditório", in_agua_potavel = "água potável"
)

#' Os recursos de acessibilidade da ferramenta `escola` (#1104)
#' @keywords internal
chat_escola_acessibilidade_itens <- c(
  in_acessibilidade_rampas = "rampas", in_acessibilidade_corrimao = "corrimão",
  in_acessibilidade_elevador = "elevador", in_acessibilidade_pisos_tateis = "pisos táteis",
  in_acessibilidade_vao_livre = "vão livre", in_acessibilidade_sinal_sonoro = "sinal sonoro",
  in_acessibilidade_sinal_tatil = "sinal tátil", in_acessibilidade_sinal_visual = "sinal visual"
)

#' O SQL das turmas e da infraestrutura da escola (#1104)
#'
#' As turmas vêm da série (`clean.censo_escolas_serie`), com as matrículas da
#' mesma edição, para a média de alunos por turma; a infraestrutura, da
#' edição mais recente de `clean.censo_escolas`.
#' @param cod_inep INEP da escola (8 dígitos).
#' @return lista com `turmas`, `especial` (#1108) e `infraestrutura` (SQL).
#' @keywords internal
chat_escola_estrutura_sql <- function(cod_inep) {
  inep <- as.character(cod_inep)
  stopifnot(grepl("^\\d{8}$", inep))
  cols <- c(names(chat_escola_infra_itens), names(chat_escola_acessibilidade_itens))
  list(
    turmas = sprintf(paste(
      "SELECT e.nu_ano_censo AS ano, e.qt_tur_bas AS turmas, m.qt_mat_bas AS matriculas",
      "FROM clean.censo_escolas_serie e LEFT JOIN clean.censo_matriculas_serie m",
      "ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = e.nu_ano_censo",
      "WHERE e.co_entidade = %s ORDER BY e.nu_ano_censo DESC"
    ), inep),
    especial = sprintf(paste(
      "SELECT nu_ano_censo AS ano, qt_mat_bas AS total, qt_mat_esp AS especial, qt_mat_esp_cc AS classes_comuns,",
      "qt_mat_esp_ce AS classes_exclusivas FROM clean.censo_matriculas WHERE co_entidade = %s",
      "ORDER BY nu_ano_censo DESC LIMIT 1"
    ), inep),
    infraestrutura = sprintf(paste(
      "SELECT nu_ano_censo AS ano, %s, qt_salas_utilizadas AS salas_em_uso,",
      "qt_salas_utilizadas_acessiveis AS salas_acessiveis, qt_desktop_aluno AS computadores_de_mesa_alunos,",
      "qt_comp_portatil_aluno AS computadores_portateis_alunos",
      "FROM clean.censo_escolas WHERE co_entidade = %s ORDER BY nu_ano_censo DESC LIMIT 1"
    ), paste(cols, collapse = ", "), inep)
  )
}

#' Os professores da escola em frases (#1104)
#'
#' Rodada AF: com o JSON, "quantos têm pós-graduação?" saía 1 (o mestrado)
#' quando 30 tinham especialização. A frase diz que especialização é
#' pós-graduação. O Censo conta cada título (quem tem especialização e
#' mestrado aparece nos dois), por isso o total de pós-graduados é uma
#' faixa: do maior título ao total dos títulos, limitado aos professores.
#' @param prof data.frame da consulta `professores` de [chat_escola_sql()].
#' @return lista com `texto` e `contagens` (data.frame, para a conferência).
#' @keywords internal
chat_escola_professores_texto <- function(prof) {
  if (is.null(prof) || !NROW(prof)) {
    return(list(texto = "PROFESSORES: sem dados de docentes da escola no Censo.", contagens = data.frame()))
  }
  p <- prof[1, ]
  n <- function(x) { v <- suppressWarnings(as.integer(x)); if (length(v) && !is.na(v)) v else 0L }
  total <- n(p$professores); licen <- n(p$com_licenciatura)
  esp <- n(p$com_especializacao); mes <- n(p$com_mestrado); dou <- n(p$com_doutorado)
  lo <- max(esp, mes, dou); hi <- min(esp + mes + dou, total)
  pos <- if (lo == hi) as.character(lo) else sprintf("entre %d e %d", lo, hi)
  sem_pos <- if (lo == hi) as.character(total - lo) else sprintf("entre %d e %d", total - hi, total - lo)
  texto <- paste0(
    sprintf("PROFESSORES DA ESCOLA (Censo %s; copie os números como estão):\n", p$ano),
    sprintf("- %d professores no total\n", total),
    sprintf("- com curso superior: %d de %d (destes, %d com licenciatura); sem curso superior: %d de %d\n",
            n(p$com_curso_superior), total, licen, n(p$sem_curso_superior), total),
    sprintf("- sem licenciatura: %d de %d\n", max(total - licen, 0L), total),
    sprintf(paste0("- com pós-graduação (especialização, mestrado ou doutorado): %s de %d. Especialização É pós-graduação. ",
                   "Por título: %d com especialização, %d com mestrado, %d com doutorado ",
                   "(quem tem mais de um título conta em cada um)\n"), pos, total, esp, mes, dou),
    sprintf("- sem pós-graduação: %s de %d", sem_pos, total)
  )
  list(texto = texto, contagens = data.frame(
    sem_licenciatura = max(total - licen, 0L), pos_graduacao_min = lo, pos_graduacao_max = hi,
    sem_pos_min = total - hi, sem_pos_max = total - lo
  ))
}

#' As turmas da escola em frase (#1104)
#'
#' As turmas de 2025 não estão na base (decisão de 21/12/2026: o arquivo de
#' turmas de 2025 não foi baixado). Sem a frase, o modelo dizia que o Censo
#' não registra turmas (rodada AF). Diz a edição mais recente sem turmas e a
#' última com elas, com a média de alunos por turma.
#' @param tur data.frame da consulta `turmas` de [chat_escola_estrutura_sql()].
#' @return lista com `texto` e `contagens`.
#' @keywords internal
chat_escola_turmas_texto <- function(tur) {
  if (is.null(tur) || !NROW(tur)) return(list(texto = "TURMAS: sem dados de turmas da escola.", contagens = data.frame()))
  tur <- tur[order(-tur$ano), , drop = FALSE]
  com <- tur[!is.na(tur$turmas) & tur$turmas > 0, , drop = FALSE]
  aviso <- if (is.na(tur$turmas[[1]])) {
    sprintf(paste("- as turmas do Censo %s ainda não estão na base do EduMaps (o Censo registra turmas;",
                  "o arquivo dessa edição não foi carregado). NÃO diga que o Censo não registra turmas.\n"), tur$ano[[1]])
  } else ""
  if (!NROW(com)) return(list(texto = paste0("TURMAS:\n", aviso, "- sem turmas da escola nas edições da base."),
                              contagens = data.frame()))
  c1 <- com[1, ]
  media <- if (!is.na(c1$matriculas)) round(c1$matriculas / c1$turmas, 1) else NA_real_
  linha <- sprintf("- no Censo %s: %d turmas%s", c1$ano, as.integer(c1$turmas),
    if (is.na(media)) "" else sprintf(" e %d alunos, cerca de %s alunos por turma", as.integer(c1$matriculas),
                                      formatC(media, format = "f", digits = 1, decimal.mark = ",")))
  list(texto = paste0("TURMAS:\n", aviso, linha), contagens = data.frame(ano = c1$ano, alunos_por_turma = media))
}

#' A infraestrutura da escola em frases (#1104)
#'
#' Rodada AF: no SQL livre, a resposta abria com "Não" e a tabela dizia o
#' contrário, o banheiro acessível saía pelas rampas e os nomes das colunas
#' apareciam. Aqui, o que a escola tem e o que não tem, com os rótulos.
#' @param infra data.frame da consulta `infraestrutura`.
#' @keywords internal
chat_escola_infra_texto <- function(infra) {
  if (is.null(infra) || !NROW(infra)) return("INFRAESTRUTURA: sem dados de infraestrutura da escola no Censo.")
  i <- infra[1, ]
  grupo <- function(itens) {
    v <- vapply(names(itens), function(k) { x <- i[[k]]; if (is.null(x) || is.na(x)) NA_integer_ else as.integer(x) }, integer(1))
    list(tem = unname(itens[v %in% 1L]), nao = unname(itens[v %in% 0L]), sem = unname(itens[is.na(v)]))
  }
  lista <- function(x) if (length(x)) paste(x, collapse = "; ") else "nenhum"
  g <- grupo(chat_escola_infra_itens); a <- grupo(chat_escola_acessibilidade_itens)
  num <- function(x) if (is.null(x) || is.na(x)) "sem informação" else as.character(as.integer(x))
  paste0(
    sprintf("INFRAESTRUTURA DA ESCOLA (Censo %s; responda item a item, sem nomes de coluna):\n", i$ano),
    "- TEM: ", lista(g$tem), "\n",
    "- NÃO TEM: ", lista(g$nao), "\n",
    if (length(g$sem)) paste0("- sem informação: ", lista(g$sem), "\n") else "",
    "- recursos de acessibilidade que TEM: ", lista(a$tem), "; que NÃO TEM: ", lista(a$nao), "\n",
    "- biblioteca e sala de leitura são itens diferentes no Censo; o banheiro acessível é o item próprio, não as rampas\n",
    sprintf("- salas de aula em uso: %s (%s acessíveis); computadores para os alunos: %s de mesa e %s portáteis",
            num(i$salas_em_uso), num(i$salas_acessiveis), num(i$computadores_de_mesa_alunos),
            num(i$computadores_portateis_alunos))
  )
}

#' A educação especial da escola em frases (#1108)
#'
#' Rodada AG: "quantos alunos com deficiência em classes comuns?" saiu "689
#' alunos com deficiência, 581 em classes comuns": o modelo tomou o total da
#' escola por alunos com deficiência e subtraiu os 108. A frase põe o total
#' da escola ao lado, dito como total, e as classes comuns e exclusivas já
#' contadas.
#' @param esp data.frame da consulta `especial` de [chat_escola_estrutura_sql()].
#' @param infra data.frame da consulta `infraestrutura` (para a sala de AEE).
#' @return lista com `texto` e `contagens`.
#' @keywords internal
chat_escola_especial_texto <- function(esp, infra = NULL) {
  if (is.null(esp) || !NROW(esp)) return(list(texto = "EDUCAÇÃO ESPECIAL: sem dados de matrícula da escola.", contagens = data.frame()))
  e <- esp[1, ]
  n <- function(x) { v <- suppressWarnings(as.integer(x)); if (length(v) && !is.na(v)) v else 0L }
  total <- n(e$total); esp_n <- n(e$especial); cc <- n(e$classes_comuns); ce <- n(e$classes_exclusivas)
  aee <- if (!is.null(infra) && NROW(infra) && "in_sala_atendimento_especial" %in% names(infra)) infra$in_sala_atendimento_especial[[1]] else NA
  sala <- if (is.na(aee)) "sem informação da sala de AEE" else if (aee == 1) "a escola TEM sala de atendimento educacional especializado (AEE)" else "a escola NÃO TEM sala de AEE"
  texto <- paste0(
    sprintf("EDUCAÇÃO ESPECIAL (Censo %s; alunos com deficiência, transtorno do espectro autista ou altas habilidades):\n", e$ano),
    sprintf("- %d de %d alunos da escola são da educação especial (o total da escola, %d, NÃO é o número de alunos com deficiência)\n",
            esp_n, total, total),
    sprintf("- em classes comuns (incluídos): %d de %d; em classes exclusivas (especiais): %d de %d\n", cc, esp_n, ce, esp_n),
    sprintf("- %s", sala)
  )
  list(texto = texto, contagens = data.frame(especial = esp_n, classes_comuns = cc, classes_exclusivas = ce))
}

#' O que a ferramenta `escola` não cobre (#1113)
#'
#' Medição da #1110: com "SEMPRE para perguntas de alunos", o modelo parava
#' na `escola` em perguntas que ela não cobre (o transporte saía "o Censo não
#' traz"; o tempo integral, 450 no lugar de 29). A ferramenta diz o que não
#' tem e onde buscar.
#' @keywords internal
CHAT_ESCOLA_FORA <- paste(
  "ESTA FERRAMENTA NÃO TEM: cor/raça, transporte escolar, tempo integral, turno, idade e sexo dos alunos.",
  "Para esses recortes, chame run_sql em clean.censo_matriculas com WHERE co_entidade = <INEP da escola>",
  "(ex.: qt_transp_publico, qt_mat_bas_int, qt_mat_bas_preta, qt_mat_bas_parda). NÃO diga que o Censo não tem esses dados."
)

#' Ferramenta `escola`: os alunos, os professores, as turmas e a
#' infraestrutura da escola do gestor
#' @keywords internal
chat_tool_escola <- function(con, contexto, estado) {
  contexto <- contexto %||% list()
  ellmer::tool(
    function() {
      inep <- contexto$cod_inep
      if (is.null(inep) || !grepl("^\\d{8}$", as.character(inep))) {
        return("Sem escola na conta: a ferramenta escola só responde pela escola do gestor.")
      }
      sqls <- c(chat_escola_sql(inep), chat_escola_estrutura_sql(inep))
      # a origem dita: o leitor de FROM/JOIN tomaria o LATERAL por tabela
      origens <- c(matriculas = "clean.censo_matriculas_serie", professores = "clean.censo_docentes",
                   turmas = "clean.censo_escolas_serie", especial = "clean.censo_matriculas",
                   infraestrutura = "clean.censo_escolas")
      res <- list()
      for (nome in names(sqls)) {
        r <- tryCatch(DBI::dbGetQuery(con, sqls[[nome]]), error = function(e) e)
        if (inherits(r, "error")) return(paste("ERRO DE BANCO:", conditionMessage(r)))
        chat_registrar_consulta(estado, sqls[[nome]], r, origens[[nome]], pronta = TRUE)
        res[[nome]] <- r
      }
      prof <- chat_escola_professores_texto(res$professores)
      tur <- chat_escola_turmas_texto(res$turmas)
      esp <- chat_escola_especial_texto(res$especial, res$infraestrutura)
      # as contas feitas aqui entram nos resultados, para a conferência dos números
      estado$resultados <- c(estado$resultados, Filter(NROW, list(prof$contagens, tur$contagens, esp$contagens)))
      txt <- paste0(
        "A escola do gestor no Censo (mesmos números do painel).\n",
        "MATRICULAS: uma linha por edição e etapa (só as etapas com matrícula; o total é a educação básica):\n",
        as.character(jsonlite::toJSON(res$matriculas, dataframe = "rows", na = "null", auto_unbox = TRUE)), "\n",
        prof$texto, "\n", tur$texto, "\n", esp$texto, "\n", chat_escola_infra_texto(res$infraestrutura), "\n",
        CHAT_ESCOLA_FORA
      )
      chat_guardar_texto(estado, txt)
    },
    paste(
      "Os alunos (matrículas por etapa, nas edições da série do Censo), os professores (quantos e a formação:",
      "curso superior, licenciatura, pós-graduação), as turmas, a educação especial (alunos com deficiência, em classes",
      "comuns ou exclusivas, sala de AEE) e a infraestrutura (biblioteca, sala de leitura,",
      "laboratórios, quadra, internet, banheiro acessível, acessibilidade, salas, computadores) da escola do gestor.",
      "Use SEMPRE para perguntas de matrículas por etapa, queda de matrícula, professores, turmas, educação especial,",
      "alunos com deficiência, inclusão ou infraestrutura da escola, em vez de run_sql.",
      "NÃO tem cor/raça, transporte escolar, tempo integral, turno, idade nem sexo dos alunos: para esses, use run_sql",
      "em clean.censo_matriculas filtrado na escola."
    )
  )
}

#' O SQL da ferramenta `pdde`: os repasses do PDDE da escola (#1096)
#'
#' A mesma fonte do painel do PDDE da escola (`analytics.pdde_escola_mes`,
#' #714): o total e o número de meses com repasse por ano, os repasses mês a
#' mês e o ano que a carga ainda não fechou (#1077: o ano da data da carga de
#' `clean.pdde_uex`, até o último mês carregado dele).
#' @param cod_inep INEP da escola (8 dígitos).
#' @return lista com `totais`, `meses` e `aberto` (SQL).
#' @keywords internal
chat_pdde_sql <- function(cod_inep) {
  inep <- as.character(cod_inep)
  stopifnot(grepl("^\\d{8}$", inep))
  list(
    totais = sprintf(paste(
      "SELECT left(ano_mes, 4)::int AS ano, count(DISTINCT ano_mes)::int AS meses_com_repasse,",
      "round(sum(valor)::numeric, 2) AS total_recebido",
      "FROM analytics.pdde_escola_mes WHERE codigo_inep = %s GROUP BY 1 ORDER BY 1"
    ), inep),
    meses = sprintf(paste(
      "SELECT left(ano_mes, 4)::int AS ano, right(ano_mes, 2)::int AS mes, round(sum(valor)::numeric, 2) AS valor",
      "FROM analytics.pdde_escola_mes WHERE codigo_inep = %s GROUP BY 1, 2 ORDER BY 1, 2"
    ), inep),
    aberto = paste(
      "SELECT left(d, 4)::int AS ano_aberto,",
      "(SELECT max(right(ano_mes, 2)::int) FROM clean.pdde_uex WHERE left(ano_mes, 4) = left(d, 4)) AS carregado_ate_o_mes",
      "FROM (SELECT to_char(COALESCE(retrieved_at, import_timestamp) AT TIME ZONE 'America/Sao_Paulo', 'YYYY-MM') AS d",
      "FROM clean.import_metadata WHERE table_name = 'clean.pdde_uex' ORDER BY import_timestamp DESC LIMIT 1) x"
    )
  )
}

#' O aviso do ano aberto, a partir da linha da consulta `aberto`
#' @keywords internal
chat_pdde_aviso_aberto <- function(aberto) {
  if (is.null(aberto) || !NROW(aberto) || is.na(aberto$carregado_ate_o_mes[[1]])) {
    return("Nenhum ano aberto: os anos da tabela estão completos.")
  }
  meses <- c("janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho",
             "agosto", "setembro", "outubro", "novembro", "dezembro")
  sprintf(paste(
    "O ano %d está ABERTO: a base vai até %s; os meses depois não foram carregados",
    "(não é 'sem repasse'). Diga isso se falar de %d."
  ), aberto$ano_aberto[[1]], meses[[aberto$carregado_ate_o_mes[[1]]]], aberto$ano_aberto[[1]])
}

#' Ferramenta `pdde`: o PDDE que a escola do gestor recebeu
#' @keywords internal
chat_tool_pdde <- function(con, contexto, estado) {
  contexto <- contexto %||% list()
  ellmer::tool(
    function() {
      inep <- contexto$cod_inep
      if (is.null(inep) || !grepl("^\\d{8}$", as.character(inep))) {
        return("Sem escola na conta: a ferramenta pdde só responde pela escola do gestor.")
      }
      sqls <- chat_pdde_sql(inep)
      res <- list()
      for (nome in names(sqls)) {
        r <- tryCatch(DBI::dbGetQuery(con, sqls[[nome]]), error = function(e) e)
        if (inherits(r, "error")) return(paste("ERRO DE BANCO:", conditionMessage(r)))
        res[[nome]] <- r
      }
      origem <- "analytics.pdde_escola_mes"
      chat_registrar_consulta(estado, sqls$totais, res$totais, origem, pronta = TRUE)
      chat_registrar_consulta(estado, sqls$meses, res$meses, origem, pronta = TRUE)
      if (!NROW(res$totais)) {
        return(paste(
          "SEM REPASSE LIGADO: o EduMaps não ligou a escola a uma Unidade Executora (UEx) do PDDE, então não sabe",
          "quanto ela recebeu. NÃO diga R$ 0: diga que o valor não está disponível para esta escola e que o gestor",
          "pode confirmar a UEx no painel do PDDE da escola."
        ))
      }
      txt <- paste0(
        "PDDE (Programa Dinheiro Direto na Escola) da escola do gestor, os mesmos números do painel do PDDE da escola. ",
        "Fonte: CGU, Portal da Transparência, transferências mensais (ação 0515). Valores em reais.\n",
        chat_pdde_aviso_aberto(res$aberto), "\n",
        "TOTAIS POR ANO:\n", as.character(jsonlite::toJSON(res$totais, dataframe = "rows", na = "null", auto_unbox = TRUE)), "\n",
        "MÊS A MÊS:\n", as.character(jsonlite::toJSON(res$meses, dataframe = "rows", na = "null", auto_unbox = TRUE))
      )
      chat_guardar_texto(estado, txt)
    },
    paste(
      "Os repasses do PDDE (Programa Dinheiro Direto na Escola) que a escola do gestor recebeu: o total por ano e mês a mês.",
      "Use SEMPRE para perguntas de PDDE, de dinheiro ou repasse da escola, em vez de run_sql."
    )
  )
}

#' O SQL da ferramenta `rede`: as contagens da rede do município (#1101)
#'
#' Duas consultas. `totais`: escolas, matrículas por etapa e professores da
#' rede, de `analytics.mv_rede_escolas` (a do painel da rede). `ideb`: as
#' escolas da rede com IDEB na **edição mais recente** (#1100), uma linha
#' por escola e etapa, com o nome; a ferramenta conta e ordena em R, para o
#' modelo não ter de escrever a contagem.
#' @param cod_municipio código IBGE (7 dígitos).
#' @param rede "municipal" ou "estadual".
#' @return lista com `totais`, `ideb`, `serie` (#1105) e `escolas` (#1109) (SQL).
#' @keywords internal
chat_rede_sql <- function(cod_municipio, rede = "municipal") {
  mun <- as.character(cod_municipio)
  stopifnot(grepl("^\\d{7}$", mun), rede %in% c("municipal", "estadual"))
  dep <- if (rede == "municipal") 3L else 2L
  etapa <- "CASE etapa WHEN 'fundamental_i' THEN 'anos iniciais' WHEN 'fundamental_ii' THEN 'anos finais' WHEN 'ensino_medio' THEN 'ensino médio' ELSE etapa END"
  list(
    totais = sprintf(paste(
      "SELECT rede, total_escolas AS escolas, total_matriculas AS matriculas, matriculas_creche AS creche,",
      "matriculas_pre AS pre_escola, matriculas_fundamental_ai AS anos_iniciais, matriculas_fundamental_af AS anos_finais,",
      "matriculas_medio AS ensino_medio, matriculas_eja AS eja, matriculas_especial AS educacao_especial,",
      "matriculas_profissional AS educacao_profissional, total_docentes AS professores,",
      "(SELECT max(nu_ano_censo) FROM clean.censo_matriculas_serie) AS ano_censo",
      "FROM analytics.mv_rede_escolas WHERE co_municipio = '%s' AND rede = '%s'"
    ), mun, rede),
    ideb = sprintf(paste(
      "SELECT %s AS etapa, ano, no_escola AS escola, round(ideb_observado, 1) AS ideb",
      "FROM clean.ideb_notas_escolas WHERE co_municipio = %s AND lower(rede) = '%s' AND ideb_observado IS NOT NULL",
      "AND ano = (SELECT max(ano) FROM clean.ideb_notas_escolas WHERE ideb_observado IS NOT NULL)",
      "ORDER BY etapa, ideb_observado, no_escola"
    ), etapa, mun, rede),
    # #1105: a série das edições do Censo, a mesma das matrículas do painel
    serie = sprintf(paste(
      "SELECT nu_ano_censo AS ano, count(*) FILTER (WHERE qt_mat_bas > 0) AS escolas, sum(qt_mat_bas) AS matriculas,",
      "sum(qt_mat_inf_cre) AS creche, sum(qt_mat_inf_pre) AS pre_escola, sum(qt_mat_fund_ai) AS anos_iniciais,",
      "sum(qt_mat_fund_af) AS anos_finais, sum(qt_mat_med) AS ensino_medio, sum(qt_mat_eja) AS eja,",
      "sum(qt_mat_esp) AS educacao_especial, sum(qt_mat_prof) AS educacao_profissional",
      "FROM clean.censo_matriculas_serie WHERE co_municipio = %s AND tp_dependencia = %d",
      "GROUP BY nu_ano_censo ORDER BY nu_ano_censo"
    ), mun, dep),
    # #1109: escola a escola, as duas últimas edições; a escola entra pela
    # rede e pelo município da edição mais recente
    escolas = sprintf(paste(
      "WITH u AS (SELECT max(nu_ano_censo) AS a1 FROM clean.censo_matriculas_serie),",
      "s AS (SELECT co_entidade,",
      "max(qt_mat_bas) FILTER (WHERE nu_ano_censo = (SELECT a1 FROM u)) AS m1,",
      "max(qt_mat_bas) FILTER (WHERE nu_ano_censo = (SELECT a1 - 1 FROM u)) AS m0,",
      "max(co_municipio) FILTER (WHERE nu_ano_censo = (SELECT a1 FROM u)) AS mu,",
      "max(tp_dependencia) FILTER (WHERE nu_ano_censo = (SELECT a1 FROM u)) AS dep",
      "FROM clean.censo_matriculas_serie WHERE nu_ano_censo >= (SELECT a1 - 1 FROM u)",
      "AND co_entidade IN (SELECT co_entidade FROM clean.censo_matriculas_serie WHERE co_municipio = %s AND tp_dependencia = %d)",
      "GROUP BY co_entidade)",
      "SELECT e.no_entidade AS escola, (SELECT a1 - 1 FROM u) AS ano_anterior, (SELECT a1 FROM u) AS ano,",
      "s.m0 AS matriculas_anterior, s.m1 AS matriculas",
      "FROM s LEFT JOIN clean.censo_escolas e ON e.co_entidade = s.co_entidade AND e.nu_ano_censo = (SELECT a1 FROM u)",
      "WHERE s.mu = %s AND s.dep = %d AND s.m1 > 0 ORDER BY s.m1 - s.m0, e.no_entidade"
    ), mun, dep, mun, dep)
  )
}

#' As escolas da rede que perderam e ganharam matrícula, em frases (#1109)
#'
#' Rodada AG: "quantas escolas perderam matrícula?" parava em "a ferramenta
#' não lista escola por escola" (eram 36 de 60). Aqui, a contagem entre as
#' duas últimas edições e as maiores quedas e altas com os nomes.
#' @param esc data.frame da consulta `escolas` de [chat_rede_sql()].
#' @param n quantas escolas em cada lista.
#' @return lista com `texto` e `contagens`.
#' @keywords internal
chat_rede_escolas_texto <- function(esc, n = 5L) {
  if (is.null(esc) || !NROW(esc)) return(list(texto = "ESCOLA A ESCOLA: sem escolas desta rede na série.", contagens = list()))
  num <- function(x) formatC(as.numeric(x), format = "d", big.mark = ".", decimal.mark = ",")
  a0 <- esc$ano_anterior[[1]]; a1 <- esc$ano[[1]]
  novas <- esc[is.na(esc$matriculas_anterior), , drop = FALSE]
  d <- esc[!is.na(esc$matriculas_anterior), , drop = FALSE]
  d$diferenca <- as.numeric(d$matriculas) - as.numeric(d$matriculas_anterior)
  d$escola[is.na(d$escola)] <- "(escola sem nome no Censo)"
  perd <- sum(d$diferenca < 0); ganh <- sum(d$diferenca > 0); igual <- sum(d$diferenca == 0)
  lista <- function(x) paste(sprintf("%s (%s → %s, %s%s)", x$escola, num(x$matriculas_anterior), num(x$matriculas),
                                     ifelse(x$diferenca > 0, "+", "-"), num(abs(x$diferenca))), collapse = "; ")
  quedas <- head(d[d$diferenca < 0, , drop = FALSE][order(d$diferenca[d$diferenca < 0]), , drop = FALSE], n)
  altas <- head(d[d$diferenca > 0, , drop = FALSE][order(-d$diferenca[d$diferenca > 0]), , drop = FALSE], n)
  texto <- paste0(
    sprintf(paste("ESCOLA A ESCOLA, DE %s PARA %s, SÓ AS ESCOLAS DESTA REDE (a contagem e as listas já estão",
                  "completas: copie os números e NÃO refaça com run_sql, que misturaria outras redes):\n"), a0, a1),
    sprintf("- das %d escolas com matrícula nos dois anos: %d PERDERAM matrícula, %d GANHARAM e %d ficaram iguais\n",
            nrow(d), perd, ganh, igual),
    if (nrow(novas)) sprintf("- e %d escola(s) sem matrícula em %s (nova na rede ou reaberta)\n", nrow(novas), a0) else "",
    if (nrow(quedas)) sprintf("- as maiores quedas: %s\n", lista(quedas)) else "",
    if (nrow(altas)) sprintf("- as maiores altas: %s", lista(altas)) else ""
  )
  # as diferenças das listas entram na conferência (a consulta tem valores demais para os pares)
  lst <- rbind(quedas, altas)
  list(texto = sub("\n$", "", texto),
       contagens = list(
         data.frame(escolas = nrow(d), perderam = perd, ganharam = ganh, iguais = igual, novas = nrow(novas)),
         data.frame(diferenca = abs(lst$diferenca))
       ))
}

#' A série da matrícula da rede em frases (#1105)
#'
#' Rodada AF: "a rede perdeu ou ganhou matrícula de 2024 para 2025?" caía no
#' SQL livre e saía um ganho de 7.361 quando a rede perdeu 459. Aqui, o total
#' de cada edição e a diferença entre edições seguidas já vêm calculados,
#' com a palavra (perdeu/ganhou) e por etapa.
#' @param serie data.frame da consulta `serie` de [chat_rede_sql()].
#' @return lista com `texto` e `contagens` (as diferenças, para a conferência).
#' @keywords internal
chat_rede_serie_texto <- function(serie) {
  if (is.null(serie) || !NROW(serie)) {
    return(list(texto = "SÉRIE DA MATRÍCULA: sem a série desta rede.", contagens = data.frame()))
  }
  serie <- serie[order(serie$ano), , drop = FALSE]
  num <- function(x) formatC(as.numeric(x), format = "d", big.mark = ".", decimal.mark = ",")
  etapas <- c(creche = "creche", pre_escola = "pré-escola", anos_iniciais = "anos iniciais",
              anos_finais = "anos finais", ensino_medio = "ensino médio", eja = "EJA",
              educacao_especial = "educação especial", educacao_profissional = "educação profissional")
  verbo <- function(d) if (d < 0) sprintf("PERDEU %s", num(-d)) else if (d > 0) sprintf("GANHOU %s", num(d)) else "ficou igual"
  sinal <- function(d) if (d > 0) paste0("+", num(d)) else if (d < 0) paste0("-", num(-d)) else "0"
  v <- function(x) { x <- suppressWarnings(as.numeric(x)); ifelse(is.na(x), 0, x) }
  anos <- sprintf("- %s: %s matrículas, em %s escolas com matrícula", serie$ano, num(v(serie$matriculas)), num(v(serie$escolas)))
  difs <- character(); cont <- list()
  if (nrow(serie) > 1) for (k in nrow(serie):2) {
    a0 <- serie[k - 1, ]; a1 <- serie[k, ]
    d <- v(a1$matriculas) - v(a0$matriculas)
    pct <- if (v(a0$matriculas) > 0) formatC(100 * d / v(a0$matriculas), format = "f", digits = 1, decimal.mark = ",") else NA
    por <- vapply(names(etapas), function(e) {
      if (is.null(a1[[e]]) || (v(a1[[e]]) == 0 && v(a0[[e]]) == 0)) "" else sprintf("%s %s", etapas[[e]], sinal(v(a1[[e]]) - v(a0[[e]])))
    }, character(1))
    difs <- c(difs, sprintf("- de %s para %s, a rede %s matrículas%s (%s → %s). Por etapa: %s",
      a0$ano, a1$ano, verbo(d), if (is.na(pct)) "" else sprintf(" (%s%%)", pct),
      num(v(a0$matriculas)), num(v(a1$matriculas)), paste(por[nzchar(por)], collapse = "; ")))
    cont[[length(cont) + 1]] <- data.frame(de = a0$ano, para = a1$ano, diferenca = d, diferenca_absoluta = abs(d),
      t(vapply(names(etapas), function(e) abs(v(a1[[e]]) - v(a0[[e]])), numeric(1))))
  }
  list(
    texto = paste0("SÉRIE DA MATRÍCULA DA REDE (Censo, a mesma série do painel; copie os números e a palavra PERDEU/GANHOU):\n",
                   paste(c(anos, difs), collapse = "\n")),
    contagens = if (length(cont)) do.call(rbind, cont) else data.frame()
  )
}

#' O resumo do IDEB das escolas da rede, em frases prontas
#'
#' Por etapa: quantas escolas têm nota, a média simples (dita como média, não
#' o IDEB oficial), as 5 mais baixas e as 5 mais altas com o nome e, com
#' `limite`, quantas ficam abaixo dele e quais (até 30).
#' @keywords internal
chat_rede_ideb_texto <- function(ideb, limite = NULL) {
  if (is.null(ideb) || !NROW(ideb)) return("IDEB: nenhuma escola da rede com nota na edição mais recente.")
  fmt <- function(x) formatC(as.numeric(x), format = "f", digits = 1, decimal.mark = ",")
  lista <- function(d) paste(sprintf("%s (%s)", d$escola, fmt(d$ideb)), collapse = "; ")
  partes <- character()
  for (et in unique(ideb$etapa)) {
    d <- ideb[ideb$etapa == et, , drop = FALSE]
    d <- d[order(d$ideb, d$escola), , drop = FALSE]
    n <- nrow(d)
    txt <- sprintf("- %s, edição %s: %d escolas com nota; média simples das escolas %s (não é o IDEB oficial da rede).",
                   et, d$ano[[1]], n, fmt(mean(d$ideb)))
    txt <- c(txt, sprintf("  As mais baixas: %s.", lista(utils::head(d, 5))),
             sprintf("  As mais altas: %s.", lista(utils::head(d[order(-d$ideb, d$escola), , drop = FALSE], 5))))
    if (!is.null(limite) && !is.na(limite)) {
      abaixo <- d[d$ideb < limite, , drop = FALSE]
      acima <- d[d$ideb > limite, , drop = FALSE]
      acima <- acima[order(-acima$ideb, acima$escola), , drop = FALSE]
      faixa <- function(rotulo, x) sprintf("  %s %s: %d de %d escolas%s", rotulo, fmt(limite), nrow(x), n,
        if (nrow(x)) paste0(": ", lista(utils::head(x, 30)), if (nrow(x) > 30) " (e outras)" else "", ".") else ".")
      txt <- c(txt, faixa("Abaixo de", abaixo), faixa("Acima de", acima))
    }
    partes <- c(partes, txt)
  }
  paste0("IDEB DAS ESCOLAS DA REDE (copie os números como estão):\n", paste(partes, collapse = "\n"))
}

#' Os totais da rede em frases prontas
#' @keywords internal
chat_rede_totais_texto <- function(totais) {
  if (is.null(totais) || !NROW(totais)) return("Sem dados da rede neste município.")
  t <- totais[1, ]
  num <- function(x) formatC(as.numeric(x), format = "d", big.mark = ".", decimal.mark = ",")
  etapas <- c(creche = "creche", pre_escola = "pré-escola", anos_iniciais = "anos iniciais do fundamental",
              anos_finais = "anos finais do fundamental", ensino_medio = "ensino médio", eja = "EJA",
              educacao_especial = "educação especial", educacao_profissional = "educação profissional")
  linhas <- vapply(names(etapas), function(k) {
    v <- t[[k]]
    if (is.null(v) || is.na(v) || v == 0) "" else sprintf("- %s: %s matrículas", etapas[[k]], num(v))
  }, character(1))
  paste0(
    sprintf("REDE %s (Censo %s, os números do painel da rede): %s escolas, %s matrículas, %s professores.\n",
            toupper(t$rede), t$ano_censo, num(t$escolas), num(t$matriculas), num(t$professores)),
    paste(linhas[nzchar(linhas)], collapse = "\n")
  )
}

#' Ferramenta `rede`: as contagens da rede do município do escopo (#1101)
#' @keywords internal
chat_tool_rede <- function(con, contexto, estado) {
  contexto <- contexto %||% list()
  ellmer::tool(
    function(rede = "municipal", limite_ideb = NULL) {
      mun <- contexto$cod_municipio
      if (is.null(mun) || !grepl("^\\d{7}$", as.character(mun))) {
        return("Sem município no escopo: a ferramenta rede responde pelo município da conta.")
      }
      rede <- tolower(trimws(rede %||% "municipal"))
      if (!(rede %in% c("municipal", "estadual"))) rede <- "municipal"
      lim <- suppressWarnings(as.numeric(sub(",", ".", as.character(limite_ideb %||% NA), fixed = TRUE)))
      sqls <- chat_rede_sql(mun, rede)
      res <- list()
      for (nome in names(sqls)) {
        r <- tryCatch(DBI::dbGetQuery(con, sqls[[nome]]), error = function(e) e)
        if (inherits(r, "error")) return(paste("ERRO DE BANCO:", conditionMessage(r)))
        res[[nome]] <- r
      }
      chat_registrar_consulta(estado, sqls$totais, res$totais, "analytics.mv_rede_escolas", pronta = TRUE)
      # a contagem feita aqui entra nos resultados, para a conferência dos números
      ideb <- res$ideb
      contagens <- if (NROW(ideb)) do.call(rbind, lapply(split(ideb, ideb$etapa), function(d) data.frame(
        etapa = d$etapa[[1]], escolas_com_nota = nrow(d), media = round(mean(d$ideb), 1),
        abaixo_do_limite = if (is.na(lim)) NA_integer_ else sum(d$ideb < lim),
        acima_do_limite = if (is.na(lim)) NA_integer_ else sum(d$ideb > lim)
      ))) else data.frame()
      chat_registrar_consulta(estado, sqls$ideb, ideb, "clean.ideb_notas_escolas", pronta = TRUE)
      chat_registrar_consulta(estado, sqls$serie, res$serie, "clean.censo_matriculas_serie", pronta = TRUE)
      serie <- chat_rede_serie_texto(res$serie)
      chat_registrar_consulta(estado, sqls$escolas, res$escolas, "clean.censo_matriculas_serie", pronta = TRUE)
      escolas <- chat_rede_escolas_texto(res$escolas)
      estado$resultados <- c(estado$resultados, Filter(NROW, c(list(contagens, serie$contagens), escolas$contagens)))
      txt <- paste0(chat_rede_totais_texto(res$totais), "\n", serie$texto, "\n", escolas$texto, "\n",
             chat_rede_ideb_texto(ideb, if (is.na(lim)) NULL else lim))
      chat_guardar_texto(estado, txt)
    },
    paste(
      "As contagens da rede municipal ou estadual do município da conta: escolas, matrículas por etapa (creche,",
      "pré-escola...), professores, a série da matrícula ano a ano (total e por etapa, com quanto a rede perdeu ou",
      "ganhou entre as edições), quantas escolas perderam ou ganharam matrícula (com as maiores quedas e altas, pelo",
      "nome), e as escolas da rede pelo IDEB de cada etapa, com o nome: as 5 mais baixas, as 5",
      "mais altas e, com limite_ideb, quais ficam abaixo e acima do valor.",
      "Use SEMPRE para perguntas de quantos alunos/escolas/professores da rede, de quantas/quais escolas perderam ou",
      "ganharam matrícula, de quanto a matrícula da rede caiu,",
      "subiu, perdeu ou ganhou entre anos, e de quais escolas da rede têm o IDEB mais baixo, mais alto, abaixo ou",
      "acima de um valor, em vez de run_sql."
    ),
    arguments = list(
      rede = ellmer::type_string("'municipal' (padrão) ou 'estadual'", required = FALSE),
      limite_ideb = ellmer::type_number("Um valor de IDEB para listar as escolas abaixo e acima dele (ex.: 6)", required = FALSE)
    )
  )
}
