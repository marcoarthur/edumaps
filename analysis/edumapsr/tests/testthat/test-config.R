# Testes de chat_config(): defaults de env + override do Painel de Configuração.
# Garantem que o override (api_key/provider/model/url) sobrepõe a env e que o
# engine derivado acompanha o provider efetivo.

# As variáveis valem até o fim do test_that que chamou (on.exit no frame dele).
# Antes era um reg.finalizer num ambiente do arquivo: o finalizer rodava quando
# o coletor de lixo recolhia o ambiente, num momento qualquer de outro arquivo,
# e apagava o EDUMAPS_LLM_PROVIDER=mock do test-diretrizes.R no meio do teste.
local_env <- function(..., .frame = parent.frame()) {
  vals <- list(...)
  old <- lapply(names(vals), function(n) Sys.getenv(n, unset = NA))
  names(old) <- names(vals)
  do.call(Sys.setenv, vals)
  do.call(on.exit, list(substitute(
    for (n in names(OLD)) {
      if (is.na(OLD[[n]])) Sys.unsetenv(n)
      else do.call(Sys.setenv, stats::setNames(list(OLD[[n]]), n))
    }, list(OLD = old)), add = TRUE), envir = .frame)
  invisible(old)
}

test_that("chat_config usa defaults de env", {
  local_env(
    EDUMAPS_LLM_PROVIDER = "ollama",
    EDUMAPS_LLM_MODEL = "qwen2.5:3b",
    EDUMAPS_LLM_URL = "http://localhost:11434",
    EDUMAPS_LLM_API_KEY = ""
  )
  Sys.unsetenv("EDUMAPS_CHAT_ENGINE")
  cfg <- edumapsAnalytics:::chat_config()
  expect_equal(cfg$provider, "ollama")
  expect_equal(cfg$model, "qwen2.5:3b")
  expect_equal(cfg$engine, "tool")
  expect_equal(cfg$url, "http://localhost:11434")
  expect_equal(cfg$api_key, "")
})

test_that("chat_config override sobrepõe campos e recalcula o engine (groq)", {
  cfg <- edumapsAnalytics:::chat_config(list(
    api_key = "gsk_abc",
    provider = "groq",
    model = "openai/gpt-oss-120b"
  ))
  expect_equal(cfg$provider, "groq")
  expect_equal(cfg$api_key, "gsk_abc")
  expect_equal(cfg$model, "openai/gpt-oss-120b")
  # engine derivado segue o provider efetivo (single para groq, free TPM)
  expect_equal(cfg$engine, "single")
})

test_that("chat_config override não apaga campos não informados", {
  local_env(EDUMAPS_LLM_PROVIDER = "ollama", EDUMAPS_LLM_MODEL = "qwen2.5:3b")
  cfg <- edumapsAnalytics:::chat_config(list(api_key = "sk-teste"))
  expect_equal(cfg$provider, "ollama")
  expect_equal(cfg$model, "qwen2.5:3b")
  expect_equal(cfg$api_key, "sk-teste")
})

test_that("chat_config ignore override vazio/null", {
  base <- edumapsAnalytics:::chat_config()
  cfg <- edumapsAnalytics:::chat_config(list(api_key = "", provider = NULL))
  expect_equal(cfg$api_key, base$api_key)
  expect_equal(cfg$provider, base$provider)
  expect_identical(cfg, base)
})