#' Conferência do Assistente do Censo (#818)
#'
#' Perguntas de P1/P2 cuja resposta certa os painéis já mostram. O gabarito
#' sai do banco na hora (a mesma consulta do painel), a pergunta vai ao
#' Assistente com o provedor configurado e a resposta acerta se traz TODOS os
#' números do gabarito. O CI não tem modelo de linguagem: roda-se à mão
#' (`inst/scripts/conferencia-assistente.R`), e o relatório vai para a doc.
#'
#' @name chat-conferencia
#' @keywords internal
NULL

#' As perguntas da conferência para uma escola municipal
#'
#' Cada uma tem `id`, `pergunta` e `gabarito` (SQL que devolve os números
#' certos, `::int`, uma coluna por número esperado). As perguntas dizem os
#' anos (`pri`, `ult`, `fut`): "a edição mais recente" era ambígua para o
#' modelo (ele tomou 2029, a edição futura, por "a mais recente").
#' @param inep,mun códigos da escola e do município (inteiros).
#' @param pri,ult a primeira e a última edição do Censo na série.
#' @param fut a última edição cuja coorte da pré já nasceu.
#' @keywords internal
conferencia_perguntas <- function(inep, mun, pri, ult, fut) {
  inep <- as.integer(inep); mun <- as.integer(mun); pri <- as.integer(pri); ult <- as.integer(ult); fut <- as.integer(fut)
  list(
    list(id = "pre_escola_serie",
         pergunta = sprintf("Quantos alunos a minha escola tinha na pré-escola em %d e em %d?", pri, ult),
         gabarito = sprintf("SELECT sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %d)::int AS a, sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %d)::int AS b FROM clean.censo_matriculas_serie WHERE co_entidade = %d", pri, ult, inep)),
    list(id = "total_escola",
         pergunta = sprintf("Quantas matrículas a minha escola tem no Censo de %d?", ult),
         gabarito = sprintf("SELECT qt_mat_bas::int AS a FROM clean.censo_matriculas_serie WHERE co_entidade = %d AND nu_ano_censo = %d", inep, ult)),
    list(id = "escolas_com_pre",
         pergunta = sprintf("Quantas escolas municipais da minha cidade têm matrícula na pré-escola no Censo de %d?", ult),
         gabarito = sprintf("SELECT count(*)::int AS a FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3 AND nu_ano_censo = %d AND qt_mat_inf_pre > 0", mun, ult)),
    list(id = "escolas_municipais",
         pergunta = sprintf("Quantas escolas municipais em funcionamento há na minha cidade no Censo de %d?", ult),
         gabarito = sprintf("SELECT count(*)::int AS a FROM clean.censo_escolas WHERE co_municipio::int = %d AND tp_dependencia = 3 AND nu_ano_censo = %d AND tp_situacao_funcionamento = 1", mun, ult)),
    list(id = "creche_rede",
         pergunta = sprintf("Quantas matrículas de creche a rede municipal da minha cidade tem no Censo de %d?", ult),
         gabarito = sprintf("SELECT sum(qt_mat_inf_cre)::int AS a FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3 AND nu_ano_censo = %d", mun, ult)),
    list(id = "pre_rede_serie",
         pergunta = sprintf("Quantas matrículas de pré-escola a rede municipal da minha cidade tinha em %d e em %d?", pri, ult),
         gabarito = sprintf("SELECT sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %d)::int AS a, sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %d)::int AS b FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3", pri, ult, mun)),
    list(id = "criancas_pre_ultima",
         pergunta = sprintf("Quantas crianças da idade da pré-escola havia na minha cidade no Censo de %d?", ult),
         gabarito = sprintf("SELECT total AS a FROM analytics.mv_criancas_idade WHERE codigo_ibge = %d AND etapa = 'pre_escola' AND completo AND edicao = %d", mun, ult)),
    list(id = "criancas_pre_futuro",
         pergunta = sprintf("Quantas crianças da idade da pré-escola a minha cidade terá em %d? Elas já nasceram.", fut),
         gabarito = sprintf("SELECT total AS a FROM analytics.mv_criancas_idade WHERE codigo_ibge = %d AND etapa = 'pre_escola' AND completo AND edicao = %d", mun, fut))
  )
}

#' Os anos da conferência: a primeira e a última edição da série e a última
#' edição já nascida da pré
#' @keywords internal
conferencia_anos <- function(consultar) {
  a <- consultar("SELECT min(nu_ano_censo)::int AS pri, max(nu_ano_censo)::int AS ult FROM clean.censo_matriculas_serie")
  f <- consultar("SELECT max(edicao)::int AS fut FROM analytics.mv_criancas_idade WHERE etapa = 'pre_escola' AND completo")
  list(pri = a$pri[[1]], ult = a$ult[[1]], fut = f$fut[[1]])
}

#' Os números de um texto (aceita 1.234, 1234 e 13,6); o gabarito precisa
#' estar entre eles
#' @keywords internal
conferencia_numeros <- function(texto) {
  texto <- paste(texto, collapse = " ")
  m <- regmatches(texto, gregexpr("[0-9]{1,3}(?:\\.[0-9]{3})+(?:,[0-9]+)?|[0-9]+(?:,[0-9]+)?", texto, perl = TRUE))[[1]]
  as.numeric(sub(",", ".", gsub(".", "", m, fixed = TRUE), fixed = TRUE))
}

#' A resposta traz todos os números esperados?
#' @keywords internal
conferencia_acertou <- function(texto, esperados) {
  esperados <- esperados[!is.na(esperados)]
  length(esperados) > 0 && all(esperados %in% conferencia_numeros(texto))
}

#' Roda a conferência
#'
#' @param con conexão ao banco (o gabarito).
#' @param contexto o contexto do Assistente (`nome_escola`, `cod_inep`,
#'   `nome_municipio`, `cod_municipio`, `sg_uf`).
#' @param perguntas de [conferencia_perguntas()].
#' @param ask função `(pergunta, contexto) -> list(resposta, sql, llm)`;
#'   padrão: [ask_censo()] com o provedor configurado.
#' @param consultar função `(sql) -> data.frame` do gabarito (injetada nos
#'   testes); padrão: `con`.
#' @return data.frame: id, pergunta, esperado, acertou, resposta, sql,
#'   modelo, segundos.
#' @keywords internal
conferencia_assistente <- function(con, contexto, perguntas = NULL,
                                   ask = function(p, ctx) ask_censo(p, ctx),
                                   consultar = function(sql) DBI::dbGetQuery(con, sql)) {
  if (is.null(perguntas)) {
    an <- conferencia_anos(consultar)
    perguntas <- conferencia_perguntas(contexto$cod_inep, contexto$cod_municipio, an$pri, an$ult, an$fut)
  }
  linhas <- lapply(perguntas, function(q) {
    # numérico por texto: o integer64 do RPostgres vira lixo com as.numeric()
    esp <- vapply(as.list(consultar(q$gabarito)[1, , drop = FALSE]), function(v) as.numeric(as.character(v)), 0)
    t0 <- Sys.time()
    r <- tryCatch(ask(q$pergunta, contexto), error = function(e) list(resposta = paste("ERRO:", conditionMessage(e))))
    seg <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
    data.frame(
      id = q$id, pergunta = q$pergunta,
      esperado = paste(formatC(esp, format = "d", big.mark = ".", decimal.mark = ","), collapse = " e "),
      acertou = conferencia_acertou(r$resposta, as.numeric(esp)),
      resposta = gsub("[[:space:]]+", " ", paste(r$resposta %||% "", collapse = " ")),
      sql = paste(r$sql %||% "", collapse = " "),
      modelo = paste(r$llm$model %||% "", collapse = ""),
      segundos = seg,
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, linhas)
}

#' O relatório da conferência em markdown
#' @keywords internal
conferencia_relatorio <- function(res, contexto) {
  cel <- function(x) gsub("|", "\\|", gsub("[[:space:]]+", " ", x), fixed = TRUE)
  c(
    "# Conferência do Assistente do Censo",
    "",
    sprintf("- Data: %s", format(Sys.time(), "%Y-%m-%d %H:%M")),
    sprintf("- Escola: %s (INEP %s), %s/%s", contexto$nome_escola, contexto$cod_inep, contexto$nome_municipio, contexto$sg_uf),
    sprintf("- Modelo: %s", paste(unique(res$modelo[nzchar(res$modelo)]), collapse = ", ")),
    sprintf("- **Acertos: %d de %d**", sum(res$acertou), nrow(res)),
    "",
    "| Pergunta | Gabarito | Acertou | Tempo (s) | Resposta | SQL |",
    "|---|---|---|---:|---|---|",
    sprintf("| %s | %s | %s | %s | %s | `%s` |", cel(res$pergunta), res$esperado, ifelse(res$acertou, "sim", "**não**"),
            res$segundos, cel(substr(res$resposta, 1, 300)), cel(substr(res$sql, 1, 400)))
  )
}
