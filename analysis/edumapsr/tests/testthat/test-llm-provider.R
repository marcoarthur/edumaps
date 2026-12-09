# #815: o provedor de LLM. A detecção do Ollama (com cache e timeout), a
# ordem Painel > ambiente > auto > remoto, o fallback na detecção e na
# chamada. Sem rede: a sonda é injetada.

com_env <- function(vars, code) {
  todas <- c("EDUMAPS_LLM_PROVIDER", "EDUMAPS_LLM_MODEL", "EDUMAPS_LLM_URL", "EDUMAPS_LLM_API_KEY",
             "EDUMAPS_LLM_REMOTE_PROVIDER", "EDUMAPS_LLM_REMOTE_MODEL", "EDUMAPS_LLM_REMOTE_URL",
             "EDUMAPS_LLM_REMOTE_API_KEY", "OLLAMA_HOST", "OLLAMA_MODEL", "EDUMAPS_CHAT_ENGINE",
             "EDUMAPS_LLM_DETECT_TTL", "EDUMAPS_LLM_DETECT_TIMEOUT_MS")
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

sonda_ok <- function(modelos = c("granite4.1:8b", "qwen3.5:9b")) {
  chamadas <- 0
  f <- function(host, timeout_s) { chamadas <<- chamadas + 1; list(ok = TRUE, modelos = modelos, erro = NULL) }
  attr(f, "n") <- function() chamadas
  f
}
sonda_fora <- function(host, timeout_s) list(ok = FALSE, modelos = character(), erro = "Connection refused")
resolver <- function(override = NULL, sonda = sonda_ok()) {
  suppressWarnings(capture.output(r <- edumapsAnalytics:::llm_resolver(edumapsAnalytics:::chat_config(override), sonda)))
  r
}

test_that("o endereço do Ollama aceita host:porta, URL e 0.0.0.0", {
  h <- edumapsAnalytics:::llm_ollama_host
  expect_equal(h(""), "http://localhost:11434")
  expect_equal(h("0.0.0.0:11434"), "http://127.0.0.1:11434")
  expect_equal(h("host.docker.internal"), "http://host.docker.internal:11434")
  expect_equal(h("http://gpu.lan:11500/"), "http://gpu.lan:11500")
})

test_that("auto, sem escolha: o Ollama de pé e com o modelo", {
  com_env(list(), {
    r <- resolver()
    expect_equal(r$provider, "ollama")
    expect_equal(r$model, "qwen3.5:9b")
    expect_equal(r$url, "http://localhost:11434")
    expect_equal(r$motivo, "auto: ollama disponível")
    expect_true(r$auto)
    expect_null(r$remoto)   # sem chave remota, sem fallback
  })
})

test_that("auto: o Ollama fora do ar cai no remoto, com o motivo", {
  com_env(list(EDUMAPS_LLM_REMOTE_API_KEY = "AIza-teste"), {
    r <- resolver(sonda = sonda_fora)
    expect_equal(r$provider, "gemini")
    expect_equal(r$model, "gemini-flash-lite-latest")
    expect_equal(r$api_key, "AIza-teste")
    expect_match(r$motivo, "^auto: ollama fora do ar em http://localhost:11434 \\(Connection refused\\); usando o remoto$")
  })
})

test_that("auto: o modelo ausente no Ollama cai no remoto", {
  com_env(list(OLLAMA_MODEL = "llama9:70b", EDUMAPS_LLM_REMOTE_PROVIDER = "groq", EDUMAPS_LLM_REMOTE_API_KEY = "gsk"), {
    r <- resolver()
    expect_equal(r$provider, "groq")
    expect_equal(r$engine, "single")
    expect_match(r$motivo, "modelo llama9:70b ausente")
  })
})

test_that("auto sem Ollama e sem remoto: um erro que diz o porquê", {
  com_env(list(), {
    expect_error(resolver(sonda = sonda_fora), class = "chat_provider_error",
                 regexp = "ollama fora do ar.*nenhum provedor remoto")
  })
})

test_that("a chave do Painel serve de remota no auto", {
  com_env(list(), {
    r <- resolver(override = list(provider = "auto", api_key = "AIza-painel"), sonda = sonda_fora)
    expect_equal(r$provider, "gemini")
    expect_equal(r$api_key, "AIza-painel")
  })
})

test_that("a ordem: o Painel vence o ambiente; escolha explícita sem detecção", {
  com_env(list(EDUMAPS_LLM_PROVIDER = "ollama"), {
    s <- sonda_ok()
    r <- resolver(override = list(provider = "gemini", api_key = "AIza", model = "gemini-x"), sonda = s)
    expect_equal(r$provider, "gemini")
    expect_equal(r$motivo, "painel: gemini")
    expect_false(r$auto)
    expect_equal(attr(s, "n")(), 0)   # explícito: não sonda
  })
  com_env(list(EDUMAPS_LLM_PROVIDER = "ollama", OLLAMA_MODEL = "qwen3.5:9b"), {
    s <- sonda_ok()
    r <- resolver(sonda = s)
    expect_equal(r$motivo, "ambiente: ollama")
    expect_equal(r$model, "qwen3.5:9b")
    expect_equal(attr(s, "n")(), 0)
  })
})

test_that("remote: o remoto do auto, sem detecção", {
  com_env(list(EDUMAPS_LLM_PROVIDER = "remote", EDUMAPS_LLM_REMOTE_PROVIDER = "openai", EDUMAPS_LLM_REMOTE_API_KEY = "sk"), {
    s <- sonda_ok()
    r <- resolver(sonda = s)
    expect_equal(r$provider, "openai")
    expect_equal(r$motivo, "ambiente: remoto")
    expect_equal(attr(s, "n")(), 0)
  })
  com_env(list(EDUMAPS_LLM_PROVIDER = "remote"), {
    expect_error(resolver(), class = "chat_provider_error", regexp = "não tem chave")
  })
})

test_that("a detecção tem cache por TTL", {
  com_env(list(EDUMAPS_LLM_DETECT_TTL = "60"), {
    s <- sonda_ok()
    t0 <- Sys.time()
    edumapsAnalytics:::llm_ollama_disponivel("http://x:11434", s, agora = t0)
    edumapsAnalytics:::llm_ollama_disponivel("http://x:11434", s, agora = t0 + 30)
    expect_equal(attr(s, "n")(), 1)
    edumapsAnalytics:::llm_ollama_disponivel("http://x:11434", s, agora = t0 + 61)
    expect_equal(attr(s, "n")(), 2)
  })
})

test_that("a sonda real: servidor fora devolve ok = FALSE dentro do timeout, sem falhar", {
  t0 <- Sys.time()
  r <- edumapsAnalytics:::llm_sonda_ollama("http://127.0.0.1:1", 0.5)
  expect_false(r$ok)
  expect_true(nzchar(r$erro))
  expect_lt(as.numeric(difftime(Sys.time(), t0, units = "secs")), 3)
})

test_that("o modelo casa com e sem a tag", {
  tem <- edumapsAnalytics:::llm_tem_modelo
  expect_true(tem(c("granite4.1:latest"), "granite4.1"))
  expect_true(tem(c("granite4.1:8b"), "granite4.1:8b"))
  expect_false(tem(c("granite4.1:8b"), "granite4.1"))
})

test_that("a chamada: no auto, o Ollama que falha é refeito uma vez no remoto", {
  com_env(list(EDUMAPS_LLM_REMOTE_API_KEY = "AIza"), {
    cfg <- resolver()
    expect_equal(cfg$remoto$provider, "gemini")
    vistos <- character()
    fn <- function(c) { vistos <<- c(vistos, c$provider); if (c$provider == "ollama") stop("timeout do Ollama"); "resposta" }
    capture.output(r <- edumapsAnalytics:::llm_chamar(cfg, fn))
    expect_equal(r$valor, "resposta")
    expect_equal(vistos, c("ollama", "gemini"))
    expect_match(r$cfg$motivo, "o Ollama falhou na chamada \\(timeout do Ollama\\); refeito no remoto")
  })
})

test_that("a chamada: escolha explícita e erro do cliente não trocam de provedor", {
  com_env(list(EDUMAPS_LLM_PROVIDER = "ollama", EDUMAPS_LLM_REMOTE_API_KEY = "AIza"), {
    cfg <- resolver()
    expect_error(edumapsAnalytics:::llm_chamar(cfg, function(c) stop("caiu")), "caiu")
  })
  com_env(list(EDUMAPS_LLM_REMOTE_API_KEY = "AIza"), {
    cfg <- resolver()
    vistos <- 0
    erro400 <- function(c) { vistos <<- vistos + 1; stop(structure(class = c("edumaps_client_error", "error", "condition"), list(message = "pergunta inválida", call = NULL))) }
    expect_error(edumapsAnalytics:::llm_chamar(cfg, erro400), class = "edumaps_client_error")
    expect_equal(vistos, 1)
  })
})

test_that("o resolver é idempotente e o mock segue igual", {
  com_env(list(), {
    r <- resolver(override = list(provider = "mock"))
    expect_equal(r$provider, "mock")
    expect_identical(edumapsAnalytics:::llm_resolver(r, function(...) stop("não devia sondar")), r)
  })
})

test_that("o relatório: sem Ollama e sem remoto, o resumo automático (sem quebrar)", {
  com_env(list(), {
    cfg <- edumapsAnalytics:::chat_config()
    report <- list(titulo = "T", secoes = list(list(tipo = "tabela")), leitura_padrao = "L")
    testthat::local_mocked_bindings(llm_sonda_ollama = sonda_fora, .package = "edumapsAnalytics")
    capture.output(r <- edumapsAnalytics:::report_write_text(report, cfg, resumo_fn = function(rep, p) "resumo automático"))
    expect_equal(r$llm, "indisponivel")
    expect_equal(r$resumo, "resumo automático")
  })
})

test_that("o Ollama sem chave tem uma credencial (o ellmer exigiria OPENAI_API_KEY)", {
  cred <- edumapsAnalytics:::chat_llm_credenciais
  expect_equal(cred(list(provider = "ollama", api_key = ""))(), "ollama")
  expect_equal(cred(list(provider = "gemini", api_key = "AIza"))(), "AIza")
  expect_null(cred(list(provider = "openai", api_key = "")))
})

test_that("o remoto mock tem o seu nome de modelo; o erro da sonda vira uma linha", {
  com_env(list(EDUMAPS_LLM_REMOTE_PROVIDER = "mock"), {
    r <- resolver(sonda = sonda_fora)
    expect_equal(c(r$provider, r$model), c("mock", "mock"))
  })
  e <- edumapsAnalytics:::llm_sonda_ollama("http://127.0.0.1:1", 0.5)$erro
  expect_false(grepl("\n", e))
  expect_lte(nchar(e), 160)
})

test_that("#822: o Painel troca o provedor sem modelo nem URL: os padrões do provedor novo", {
  com_env(list(), {   # o ambiente no auto (Ollama, qwen)
    cfg <- edumapsAnalytics:::chat_config(list(provider = "gemini", api_key = "AIza"))
    expect_equal(cfg$provider, "gemini")
    expect_equal(cfg$model, "gemini-flash-lite-latest")
    expect_equal(cfg$url, "https://generativelanguage.googleapis.com/v1beta/")
    expect_equal(cfg$origem, "painel")
    cfg2 <- edumapsAnalytics:::chat_config(list(provider = "gemini", model = "gemini-2.5-flash"))
    expect_equal(cfg2$model, "gemini-2.5-flash")   # o modelo do Painel vale
  })
  com_env(list(EDUMAPS_LLM_PROVIDER = "gemini", EDUMAPS_LLM_MODEL = "gemini-x"), {
    expect_equal(edumapsAnalytics:::chat_config(list(provider = "gemini"))$model, "gemini-x")   # o mesmo provedor: o ambiente vale
  })
})
