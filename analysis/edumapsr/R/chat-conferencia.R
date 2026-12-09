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
#' certos, uma coluna numérica por número esperado).
#' @param inep,mun códigos da escola e do município (inteiros).
#' @keywords internal
conferencia_perguntas <- function(inep, mun) {
  inep <- as.integer(inep); mun <- as.integer(mun)
  ult <- "(SELECT max(nu_ano_censo) FROM clean.censo_matriculas_serie)"
  pri <- "(SELECT min(nu_ano_censo) FROM clean.censo_matriculas_serie)"
  list(
    list(id = "pre_escola_serie",
         pergunta = "Quantos alunos a minha escola tinha na pré-escola na primeira e na última edição do Censo?",
         gabarito = sprintf("SELECT sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %s) AS a, sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %s) AS b FROM clean.censo_matriculas_serie WHERE co_entidade = %d", pri, ult, inep)),
    list(id = "total_escola",
         pergunta = "Quantas matrículas a minha escola tem no Censo mais recente?",
         gabarito = sprintf("SELECT qt_mat_bas AS a FROM clean.censo_matriculas_serie WHERE co_entidade = %d AND nu_ano_censo = %s", inep, ult)),
    list(id = "escolas_com_pre",
         pergunta = "Quantas escolas municipais da minha cidade têm matrícula na pré-escola no Censo mais recente?",
         gabarito = sprintf("SELECT count(*) AS a FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3 AND nu_ano_censo = %s AND qt_mat_inf_pre > 0", mun, ult)),
    list(id = "escolas_municipais",
         pergunta = "Quantas escolas municipais com matrícula há na minha cidade no Censo mais recente?",
         gabarito = sprintf("SELECT count(*) AS a FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3 AND nu_ano_censo = %s AND qt_mat_bas > 0", mun, ult)),
    list(id = "creche_rede",
         pergunta = "Quantas matrículas de creche a rede municipal da minha cidade tem no Censo mais recente?",
         gabarito = sprintf("SELECT sum(qt_mat_inf_cre) AS a FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3 AND nu_ano_censo = %s", mun, ult)),
    list(id = "pre_rede_serie",
         pergunta = "Quantas matrículas de pré-escola a rede municipal da minha cidade tinha na primeira e na última edição do Censo?",
         gabarito = sprintf("SELECT sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %s) AS a, sum(qt_mat_inf_pre) FILTER (WHERE nu_ano_censo = %s) AS b FROM clean.censo_matriculas_serie WHERE co_municipio = %d AND tp_dependencia = 3", pri, ult, mun)),
    list(id = "criancas_pre_ultima",
         pergunta = "Quantas crianças da idade da pré-escola há na minha cidade na edição mais recente do Censo?",
         gabarito = sprintf("SELECT total AS a FROM analytics.mv_criancas_idade WHERE codigo_ibge = %d AND etapa = 'pre_escola' AND completo AND edicao = %s", mun, ult)),
    list(id = "criancas_pre_futuro",
         pergunta = "Quantas crianças da idade da pré-escola a minha cidade terá na última edição futura cujas crianças já nasceram?",
         gabarito = sprintf("SELECT total AS a FROM analytics.mv_criancas_idade WHERE codigo_ibge = %d AND etapa = 'pre_escola' AND completo ORDER BY edicao DESC LIMIT 1", mun))
  )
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
  perguntas <- perguntas %||% conferencia_perguntas(contexto$cod_inep, contexto$cod_municipio)
  linhas <- lapply(perguntas, function(q) {
    esp <- unlist(consultar(q$gabarito)[1, , drop = TRUE], use.names = FALSE)
    t0 <- Sys.time()
    r <- tryCatch(ask(q$pergunta, contexto), error = function(e) list(resposta = paste("ERRO:", conditionMessage(e))))
    seg <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
    data.frame(
      id = q$id, pergunta = q$pergunta,
      esperado = paste(format(esp, big.mark = ".", decimal.mark = ",", trim = TRUE), collapse = " e "),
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
