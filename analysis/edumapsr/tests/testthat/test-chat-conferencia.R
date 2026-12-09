# #818: a conferência do Assistente. O matcher dos números, o runner com um
# Assistente injetado (sem modelo) e o gabarito contra o banco de fixtures.

test_that("o gabarito integer64 (count/sum do Postgres) vira número certo", {
  skip_if_not_installed("bit64")
  gab <- list(g = data.frame(a = bit64::as.integer64(133), b = bit64::as.integer64(99)))
  ctx <- list(nome_escola = "E", cod_inep = 1, nome_municipio = "M", cod_municipio = 2, sg_uf = "SP")
  res <- edumapsAnalytics:::conferencia_assistente(NULL, ctx, list(list(id = "x", pergunta = "P?", gabarito = "g")),
    function(p, c) list(resposta = "De 133 para 99."), consultar = function(sql) gab[[sql]])
  expect_true(res$acertou)
  expect_equal(res$esperado, "133 e 99")
})

test_that("os números do texto: milhar com ponto, decimal com vírgula", {
  n <- edumapsAnalytics:::conferencia_numeros("Em 2025, **6.436** crianças; antes 7295 e 13,6%.")
  expect_true(all(c(2025, 6436, 7295, 13.6) %in% n))
})

test_that("acerta só com todos os números do gabarito", {
  ok <- edumapsAnalytics:::conferencia_acertou
  expect_true(ok("A pré foi de 133 em 2023 para 99 em 2025.", c(133, 99)))
  expect_false(ok("Apenas em 2025, 229 matrículas na pré.", c(133, 99)))
  expect_false(ok("75 escolas", 67))
  expect_false(ok("qualquer", NA))
})

test_that("o runner: gabarito do banco, pergunta ao Assistente, relatório", {
  gab <- list("SELECT 133 AS a, 99 AS b" = data.frame(a = 133, b = 99), "SELECT 67 AS a" = data.frame(a = 67))
  perguntas <- list(
    list(id = "a", pergunta = "P1?", gabarito = "SELECT 133 AS a, 99 AS b"),
    list(id = "b", pergunta = "P2?", gabarito = "SELECT 67 AS a")
  )
  ask <- function(p, ctx) if (p == "P1?") list(resposta = "De 133 para 99.", sql = "SELECT 1", llm = list(model = "m"))
                          else list(resposta = "São 75 escolas.", sql = "SELECT 2", llm = list(model = "m"))
  ctx <- list(nome_escola = "E", cod_inep = 1, nome_municipio = "M", cod_municipio = 2, sg_uf = "SP")
  res <- edumapsAnalytics:::conferencia_assistente(NULL, ctx, perguntas, ask, consultar = function(sql) gab[[sql]])
  expect_equal(res$acertou, c(TRUE, FALSE))
  expect_equal(res$esperado, c("133 e 99", "67"))
  rel <- edumapsAnalytics:::conferencia_relatorio(res, ctx)
  expect_true(any(grepl("Acertos: 1 de 2", rel)))
  expect_true(any(grepl("\\*\\*não\\*\\*", rel)))
})

test_that("as perguntas da escola: o gabarito roda no banco", {
  # o banco de fixtures do CI (PG* no ambiente); sem ele, pula
  con <- tryCatch(DBI::dbConnect(RPostgres::Postgres()), error = function(e) NULL)
  skip_if(is.null(con), "Banco de teste não disponível")
  on.exit(DBI::dbDisconnect(con))
  tem <- DBI::dbGetQuery(con, "SELECT to_regclass('analytics.mv_criancas_idade') IS NOT NULL AS ok")$ok
  skip_if_not(isTRUE(tem), "analytics.mv_criancas_idade ausente")
  an <- edumapsAnalytics:::conferencia_anos(function(sql) DBI::dbGetQuery(con, sql))
  nz <- function(x, d) if (is.null(x) || is.na(x)) d else x   # no CI, a MV não tem coorte completa
  for (q in edumapsAnalytics:::conferencia_perguntas(35211576, 3554102, nz(an$pri, 2023), nz(an$ult, 2025), nz(an$fut, 2029))) {
    expect_no_error(DBI::dbGetQuery(con, q$gabarito))
    expect_match(q$pergunta, "[0-9]{4}")   # as perguntas dizem o ano
  }
})

test_that("o dicionário do Assistente tem a série e as crianças da idade, com a regra da pré", {
  g <- edumapsAnalytics:::chat_glossary()
  expect_true(all(c("clean.censo_matriculas_serie", "analytics.mv_criancas_idade") %in% names(g$tabelas)))
  expect_match(g$termos[["pré-escola"]]$descricao, "qt_mat_inf_pre")
  expect_true("clean.censo_matriculas_serie" %in% edumapsAnalytics:::chat_tabelas_permitidas(g))
})
