# #839: o embedding das normas (bge-m3). A escolha do provedor (o Ollama com
# o modelo, o remoto, o erro sem nenhum), o nome canônico do modelo, os
# lotes e a conferência da dimensão. Sem rede: a sonda e a chamada são
# injetadas.

com_env_embed <- function(vars, code) {
  todas <- c("EDUMAPS_EMBED_PROVIDER", "EDUMAPS_EMBED_MODEL", "EDUMAPS_EMBED_REMOTE_URL",
             "EDUMAPS_EMBED_REMOTE_MODEL", "EDUMAPS_EMBED_REMOTE_API_KEY", "OLLAMA_HOST",
             "EDUMAPS_LLM_DETECT_TTL")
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
sonda <- function(modelos) function(host, timeout_s) list(ok = TRUE, modelos = modelos, erro = NULL)
fora <- function(host, timeout_s) list(ok = FALSE, modelos = character(), erro = "Connection refused")
resolver <- function(s) { capture.output(r <- edumapsAnalytics:::embed_resolver(s)); r }

test_that("auto: o Ollama com o bge-m3 responde", {
  com_env_embed(list(), {
    r <- resolver(sonda(c("qwen3.5:9b", "bge-m3:latest")))
    expect_equal(r$provider, "ollama")
    expect_equal(r$nome, "bge-m3")
    expect_match(r$motivo, "ollama disponível")
  })
})

test_that("auto: sem o modelo ou sem o Ollama, o remoto; sem remoto, o erro diz o porquê", {
  com_env_embed(list(EDUMAPS_EMBED_REMOTE_URL = "https://exemplo.test/v1/", EDUMAPS_EMBED_REMOTE_API_KEY = "k"), {
    r <- resolver(sonda("qwen3.5:9b"))
    expect_equal(r$provider, "remote")
    expect_equal(r$url, "https://exemplo.test/v1")
    expect_equal(r$nome, "bge-m3", info = "BAAI/bge-m3 é o mesmo modelo")
    expect_match(r$motivo, "modelo bge-m3 ausente")
    edumapsAnalytics:::llm_limpar_cache()
    expect_match(resolver(fora)$motivo, "fora do ar")
  })
  com_env_embed(list(), {
    expect_error(resolver(fora), "nenhum remoto configurado", class = "chat_provider_error")
  })
})

test_that("o nome canônico do modelo", {
  expect_equal(edumapsAnalytics:::embed_nome_modelo("bge-m3:latest"), "bge-m3")
  expect_equal(edumapsAnalytics:::embed_nome_modelo("BAAI/bge-m3"), "bge-m3")
})

test_that("os lotes, a ordem e a dimensão", {
  cfg <- list(provider = "ollama", model = "bge-m3", nome = "bge-m3", motivo = "teste")
  lotes <- integer()
  chamada <- function(cfg, textos) {
    lotes <<- c(lotes, length(textos))
    lapply(textos, function(t) rep(nchar(t), 1024L))
  }
  r <- normas_embed(c("a", "bb", "ccc", "dddd", "eeeee"), cfg, chamada, lote = 2L)
  expect_equal(lotes, c(2L, 2L, 1L))
  expect_equal(vapply(r$vetores, `[`, 1, 1), c(1, 2, 3, 4, 5))
  expect_equal(r$modelo, "bge-m3")

  curto <- function(cfg, textos) lapply(textos, function(t) rep(0, 768L))
  expect_error(normas_embed("a", cfg, curto), "768 dimensões; o banco espera 1024")
  expect_error(normas_embed(c("a", " "), cfg, chamada), class = "edumaps_client_error")
})

test_that("o mock: determinístico, de norma 1, e as palavras em comum aproximam", {
  com_env_embed(list(EDUMAPS_EMBED_PROVIDER = "mock"), {
    r <- normas_embed(c("gastos com pessoal", "pagamento de pessoal", "compra de livros"), resolver(fora))
    v <- r$vetores
    expect_equal(sum(v[[1]]^2), 1)
    expect_gt(sum(v[[1]] * v[[2]]), sum(v[[1]] * v[[3]]))
    expect_equal(normas_embed("gastos com pessoal", resolver(fora))$vetores[[1]], v[[1]])
  })
})

test_that("local_apenas: só o Ollama, mesmo com o remoto configurado (#839)", {
  com_env_embed(list(EDUMAPS_EMBED_REMOTE_URL = "https://exemplo.test/v1", EDUMAPS_EMBED_REMOTE_API_KEY = "k"), {
    capture.output(r <- edumapsAnalytics:::embed_resolver(sonda("bge-m3:latest"), local_apenas = TRUE))
    expect_equal(r$provider, "ollama")
    expect_match(r$motivo, "local_apenas")
    edumapsAnalytics:::llm_limpar_cache()
    expect_error(capture.output(edumapsAnalytics:::embed_resolver(fora, local_apenas = TRUE)),
                 "não sai do servidor", class = "chat_provider_error")
    edumapsAnalytics:::llm_limpar_cache()
    capture.output(r2 <- edumapsAnalytics:::embed_resolver(fora))
    expect_equal(r2$provider, "remote", info = "sem a trava, o remoto")
  })
})
