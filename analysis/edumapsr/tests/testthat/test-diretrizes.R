# #839: a classificação diretrizes-v1. As regras duras sobre a resposta do
# modelo (o trecho citado tem de estar entre os candidatos; a base que cita
# vedação vira vedação; a vedação sem trecho de vedação vira "não
# encontrei"), a privacidade (sem o Painel liberar, só o Ollama local) e o
# mock. Sem rede: a chamada e a sonda são injetadas.

cand <- list(
  list(id = "n15#12", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Art. 4º, III",
       texto = "Os recursos … III - na aquisição de material de consumo;", vedacao = FALSE),
  list(id = "n15#21", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Art. 4º, § 2º, II",
       texto = "§ 2º. É vedada a aplicação dos recursos … em: … II - gastos com pessoal;", vedacao = TRUE)
)
v <- function(estado, trechos, j = "porque sim") diretrizes_validar(list(estado = estado, trechos = trechos, justificativa = j), cand)

test_that("a resposta coerente passa como veio", {
  r <- v("ha_base", list("T1"))
  expect_equal(r$estado, "ha_base")
  expect_equal(r$citados, "n15#12")
  expect_null(r$regra)
  expect_equal(r$justificativa, "porque sim")
  expect_equal(v("ha_vedacao", list("t2"))$citados, "n15#21", info = "minúscula e o T")
})

test_that("sem trecho citado válido, não encontrei", {
  for (t in list(list(), list("T9"), list("X"), list("T0"))) {
    r <- v("ha_base", t)
    expect_equal(r$estado, "nao_encontrei")
    expect_equal(r$regra, "sem_trecho_citado")
    expect_equal(r$citados, character())
    expect_equal(r$justificativa, "", info = "a justificativa do modelo não vale para outro estado")
  }
})

test_that("a base que cita uma vedação é vedação", {
  r <- v("ha_base", list("T1", "T2"))
  expect_equal(r$estado, "ha_vedacao")
  expect_equal(r$regra, "base_citando_vedacao")
  expect_equal(r$estado_modelo, "ha_base")
})

test_that("a vedação sem trecho de vedação é não encontrei", {
  r <- v("ha_vedacao", list("T1"))
  expect_equal(r$estado, "nao_encontrei")
  expect_equal(r$regra, "vedacao_sem_trecho_de_vedacao")
})

test_that("estado fora dos três e não encontrei sem citação", {
  expect_equal(v("talvez", list("T1"))$estado, "nao_encontrei")
  r <- v("nao_encontrei", list("T1"))
  expect_equal(r$citados, character(), info = "o trecho seria lido como fundamento")
})

com_env_dir <- function(vars, code) {
  todas <- c("EDUMAPS_LLM_PROVIDER", "OLLAMA_HOST", "OLLAMA_MODEL", "EDUMAPS_LLM_REMOTE_API_KEY", "EDUMAPS_LLM_API_KEY")
  antes <- Sys.getenv(todas, unset = NA, names = TRUE)
  on.exit({
    for (n in todas) if (is.na(antes[[n]])) Sys.unsetenv(n) else do.call(Sys.setenv, stats::setNames(list(antes[[n]]), n))
    edumapsAnalytics:::llm_limpar_cache()
  })
  Sys.unsetenv(todas)
  if (length(vars)) do.call(Sys.setenv, vars)
  edumapsAnalytics:::llm_limpar_cache()
  force(code)
}
sonda_ok <- function(host, t) list(ok = TRUE, modelos = "qwen3.5:9b", erro = NULL)
sonda_fora <- function(host, t) list(ok = FALSE, modelos = character(), erro = "Connection refused")

test_that("sem o Painel liberar, só o Ollama local, mesmo com o remoto configurado", {
  com_env_dir(list(EDUMAPS_LLM_REMOTE_API_KEY = "k"), {
    usado <- NULL
    chamada <- function(cfg, acao, c) { usado <<- cfg; list(estado = "ha_base", trechos = list("T1"), justificativa = "x") }
    capture.output(r <- normas_classificar("compra de papel", cand, chamada = chamada, sonda = sonda_ok))
    expect_equal(usado$provider, "ollama")
    expect_null(usado$remoto, info = "sem o fallback para o remoto")
    expect_equal(r$llm$provider, "ollama")
    expect_match(r$llm$motivo, "local_apenas")
    expect_equal(r$versao, "diretrizes-v1")

    edumapsAnalytics:::llm_limpar_cache()
    expect_error(capture.output(normas_classificar("compra de papel", cand, chamada = chamada, sonda = sonda_fora)),
                 "só roda no modelo local", class = "chat_provider_error")
    edumapsAnalytics:::llm_limpar_cache()
    capture.output(r2 <- normas_classificar("compra de papel", cand, permite_remoto = TRUE, chamada = chamada, sonda = sonda_fora))
    expect_equal(r2$llm$provider, "gemini", info = "liberado no Painel: o remoto do auto")
  })
})

test_that("o falho do modelo no auto local não vai para o remoto", {
  com_env_dir(list(EDUMAPS_LLM_REMOTE_API_KEY = "k"), {
    chamada <- function(cfg, acao, c) stop("timeout")
    expect_error(capture.output(normas_classificar("compra de papel", cand, chamada = chamada, sonda = sonda_ok)), "timeout")
  })
})

test_that("o mock e as validações da entrada", {
  com_env_dir(list(EDUMAPS_LLM_PROVIDER = "mock"), {
    expect_equal(normas_classificar("pagamento de gastos com pessoal", cand)$estado, "ha_vedacao")
    expect_equal(as.character(normas_classificar("aquisição de material", cand)$citados), "n15#12")
    expect_equal(normas_classificar("mudar o horário do recreio", cand)$estado, "nao_encontrei")
    df <- data.frame(id = c("a", "b"), norma = "N", dispositivo = c("Art. 1º", "Art. 2º"),
                     texto = c("aquisição de material", "É vedada … gastos com pessoal"), vedacao = c(FALSE, TRUE))
    expect_equal(as.character(normas_classificar("pagamento de gastos com pessoal", df)$citados), "b", info = "o data.frame do plumber")
    r <- normas_classificar("qualquer", list())
    expect_equal(r$regra, "sem_candidatos")
    expect_error(normas_classificar("  ", cand), class = "edumaps_client_error")
    expect_error(normas_classificar("x", list(list(texto = "sem id"))), class = "edumaps_client_error")
  })
})

test_that("o prompt numera os trechos e marca a vedação", {
  p <- edumapsAnalytics:::diretrizes_prompt("pagar o vigia", cand)
  expect_match(p, "^Ação da escola: pagar o vigia")
  expect_match(p, "\\[T2\\] Resolução CD/FNDE nº 15/2021, Art. 4º, § 2º, II \\(VEDAÇÃO\\): ")
  expect_false(grepl("\\[T1\\][^\n]*VEDAÇÃO", p))
})

test_that("o raciocínio do modelo local desligado por padrão", {
  com_env_dir(list(), {
    expect_false(edumapsAnalytics:::diretrizes_raciocinio())
    Sys.setenv(EDUMAPS_DIRETRIZES_RACIOCINIO = "1")
    on.exit(Sys.unsetenv("EDUMAPS_DIRETRIZES_RACIOCINIO"), add = TRUE)
    expect_true(edumapsAnalytics:::diretrizes_raciocinio())
  })
})
