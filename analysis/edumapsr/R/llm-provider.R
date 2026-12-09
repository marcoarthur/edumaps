#' Provedor de LLM: o Ollama local, com detecção e fallback para o remoto
#'
#' #815. O `ellmer` já é a abstração da chamada ([chat_llm()]); aqui fica a
#' ESCOLHA do provedor. [chat_config()] diz o que foi pedido (o Painel, o
#' ambiente ou o padrão); [llm_resolver()] transforma o modo `auto` num
#' provedor concreto e registra o motivo; [llm_chamar()] faz a chamada e, no
#' `auto`, refaz uma vez no remoto se o Ollama falhar.
#'
#' Ordem (decisão do developer): o Painel de Configuração > as variáveis de
#' ambiente > a detecção do Ollama > o remoto.
#'
#' Variáveis:
#' * `EDUMAPS_LLM_PROVIDER`: `auto` (padrão), `ollama`, `gemini`, `openai`,
#'   `groq`, `mock` ou `remote` (o remoto do `auto`, sem detecção);
#' * `OLLAMA_HOST` (URL ou `host:porta`; padrão `http://localhost:11434`) e
#'   `OLLAMA_MODEL` (padrão `qwen3.5:9b`): o Ollama do `auto` e o padrão
#'   do `ollama` explícito;
#' * `EDUMAPS_LLM_REMOTE_PROVIDER` (padrão `gemini`), `_MODEL`, `_URL` e
#'   `_API_KEY` (na falta, a chave do Painel ou `EDUMAPS_LLM_API_KEY`);
#' * `EDUMAPS_LLM_DETECT_TIMEOUT_MS` (500) e `EDUMAPS_LLM_DETECT_TTL` (60 s).
#'
#' @name llm-provider
#' @keywords internal
NULL

# qwen3.5:9b: acertou a pergunta de teste do Assistente, e o granite4.1:8b
# não (decisão do developer, 2026-12-09; docs/admin/llm-provedor.md)
LLM_OLLAMA_MODEL_PADRAO <- "qwen3.5:9b"

# Os padrões de modelo e URL de cada provedor remoto
llm_padrao_modelo <- function(provider) {
  switch(provider,
    gemini = "gemini-flash-lite-latest",
    groq = "openai/gpt-oss-120b",
    openai = "gpt-4.1-mini",
    mock = "mock",
    Sys.getenv("OLLAMA_MODEL", LLM_OLLAMA_MODEL_PADRAO)
  )
}
llm_padrao_url <- function(provider) {
  switch(provider,
    gemini = "https://generativelanguage.googleapis.com/v1beta/",
    groq = "https://api.groq.com/openai/v1",
    openai = "https://api.openai.com/v1",
    mock = "",
    llm_ollama_host()
  )
}

#' O endereço do Ollama, de `OLLAMA_HOST`
#'
#' Aceita `host:porta` (o formato do próprio Ollama) ou uma URL; `0.0.0.0`
#' (o endereço de escuta do servidor) vira `127.0.0.1`.
#' @keywords internal
llm_ollama_host <- function(valor = Sys.getenv("OLLAMA_HOST", "")) {
  if (!nzchar(valor)) return("http://localhost:11434")
  if (!grepl("^https?://", valor)) valor <- paste0("http://", valor)
  valor <- sub("://0\\.0\\.0\\.0", "://127.0.0.1", valor)
  if (!grepl("://[^/]+:[0-9]+", valor)) valor <- sub("(://[^/]+)", "\\1:11434", valor)
  sub("/+$", "", valor)
}

#' Pergunta ao Ollama os modelos instalados (`GET /api/tags`)
#'
#' @return `list(ok, modelos, erro)`; nunca falha.
#' @keywords internal
llm_sonda_ollama <- function(host, timeout_s) {
  tryCatch({
    resp <- httr2::req_perform(httr2::req_timeout(
      httr2::request(paste0(host, "/api/tags")), timeout_s
    ))
    corpo <- httr2::resp_body_json(resp)
    list(ok = TRUE, modelos = vapply(corpo$models %||% list(), function(m) m$name %||% "", ""), erro = NULL)
  }, error = function(e) {
    # uma linha só, curta: vai no motivo do log e da resposta
    erro <- trimws(gsub("[[:space:]]+", " ", conditionMessage(e)))
    list(ok = FALSE, modelos = character(), erro = substr(erro, 1, 160))
  })
}

# O cache da detecção, por host: list(t, ok, modelos, erro)
.llm_cache <- new.env(parent = emptyenv())

#' Limpa o cache da detecção (testes)
#' @keywords internal
llm_limpar_cache <- function() rm(list = ls(.llm_cache), envir = .llm_cache)

#' O modelo está na lista do Ollama? (`granite4.1` casa com `granite4.1:latest`)
#' @keywords internal
llm_tem_modelo <- function(modelos, modelo) {
  alvo <- if (grepl(":", modelo, fixed = TRUE)) modelo else paste0(modelo, ":latest")
  alvo %in% modelos || modelo %in% modelos
}

#' O Ollama está de pé em `host`? Com cache de `EDUMAPS_LLM_DETECT_TTL` s
#'
#' A detecção é preguiçosa: roda na primeira chamada que pede o `auto`,
#' nunca na subida do serviço, e custa no máximo o timeout (500 ms).
#' @return `list(ok, modelos, erro)`.
#' @keywords internal
llm_ollama_disponivel <- function(host, sonda = llm_sonda_ollama, agora = Sys.time()) {
  ttl <- as.numeric(Sys.getenv("EDUMAPS_LLM_DETECT_TTL", "60"))
  c0 <- .llm_cache[[host]]
  if (!is.null(c0) && as.numeric(difftime(agora, c0$t, units = "secs")) < ttl) return(c0)
  timeout <- as.numeric(Sys.getenv("EDUMAPS_LLM_DETECT_TIMEOUT_MS", "500")) / 1000
  r <- sonda(host, timeout)
  r$t <- agora
  assign(host, r, envir = .llm_cache)
  r
}

#' O provedor remoto do modo `auto` (ou `NULL` se não está configurado)
#'
#' Configurado = `mock`, ou um provedor com chave (`EDUMAPS_LLM_REMOTE_API_KEY`
#' ou, na falta, a chave já em `cfg`, do Painel ou de `EDUMAPS_LLM_API_KEY`).
#' @keywords internal
llm_remoto <- function(cfg) {
  provider <- Sys.getenv("EDUMAPS_LLM_REMOTE_PROVIDER", "gemini")
  chave <- Sys.getenv("EDUMAPS_LLM_REMOTE_API_KEY", "")
  if (!nzchar(chave)) chave <- cfg$api_key %||% ""
  if (!identical(provider, "mock") && !nzchar(chave)) return(NULL)
  r <- cfg
  r$provider <- provider
  r$model <- Sys.getenv("EDUMAPS_LLM_REMOTE_MODEL", llm_padrao_modelo(provider))
  r$url <- Sys.getenv("EDUMAPS_LLM_REMOTE_URL", llm_padrao_url(provider))
  r$api_key <- chave
  r$engine <- Sys.getenv("EDUMAPS_CHAT_ENGINE", if (identical(provider, "groq")) "single" else "tool")
  r$remoto <- NULL
  r
}

#' Registra a escolha do provedor no log do serviço
#' @keywords internal
llm_log <- function(cfg) {
  if (identical(cfg$provider, "mock")) return(invisible(cfg))   # só nos testes e na demonstração
  cat(sprintf("[edumapsAnalytics] LLM: provedor=%s modelo=%s motivo=%s\n",
              cfg$provider, cfg$model %||% "", cfg$motivo %||% ""))
  invisible(cfg)
}

#' O que vai na resposta: `{provider, model, motivo}`
#' @keywords internal
llm_info <- function(cfg) list(provider = cfg$provider, model = cfg$model, motivo = cfg$motivo %||% "")

llm_sem_provedor <- function(msg) {
  stop(structure(
    class = c("chat_provider_error", "error", "condition"),
    list(message = msg, call = NULL)
  ))
}

#' Resolve o provedor efetivo de uma config de [chat_config()]
#'
#' Escolha explícita (`ollama`, `gemini`…, do Painel ou do ambiente): sem
#' detecção. `remote`: o remoto do `auto`. `auto`: o Ollama se ele responde e
#' tem o modelo; senão o remoto; sem nenhum dos dois, um `chat_provider_error`
#' que diz o porquê. Idempotente.
#'
#' @param cfg config de [chat_config()].
#' @param sonda função `(host, timeout_s) -> list(ok, modelos, erro)`
#'   (injetada nos testes).
#' @return a config com `provider` concreto, `motivo`, `auto` e, no `auto`
#'   com o Ollama, `remoto` (o fallback da chamada).
#' @keywords internal
llm_resolver <- function(cfg, sonda = llm_sonda_ollama) {
  if (isTRUE(cfg$resolvido)) return(cfg)
  origem <- cfg$origem %||% "ambiente"
  cfg$resolvido <- TRUE
  cfg$auto <- FALSE

  if (identical(cfg$provider, "remote")) {
    r <- llm_remoto(cfg)
    if (is.null(r)) llm_sem_provedor("EDUMAPS_LLM_PROVIDER=remote, mas o provedor remoto não tem chave (EDUMAPS_LLM_REMOTE_API_KEY).")
    r$resolvido <- TRUE
    r$auto <- FALSE
    r$motivo <- sprintf("%s: remoto", origem)
    return(llm_log(r))
  }
  if (!identical(cfg$provider, "auto")) {
    cfg$motivo <- sprintf("%s: %s", origem, cfg$provider)
    return(llm_log(cfg))
  }

  host <- llm_ollama_host()
  modelo <- Sys.getenv("OLLAMA_MODEL", LLM_OLLAMA_MODEL_PADRAO)
  remoto <- llm_remoto(cfg)
  d <- llm_ollama_disponivel(host, sonda)
  por_que <- if (!isTRUE(d$ok)) {
    sprintf("ollama fora do ar em %s (%s)", host, d$erro %||% "sem resposta")
  } else if (!llm_tem_modelo(d$modelos, modelo)) {
    sprintf("modelo %s ausente no Ollama em %s", modelo, host)
  }

  if (is.null(por_que)) {
    o <- cfg
    o$provider <- "ollama"
    o$model <- modelo
    o$url <- host
    o$api_key <- ""
    o$engine <- Sys.getenv("EDUMAPS_CHAT_ENGINE", "tool")
    o$auto <- TRUE
    o$remoto <- remoto
    o$motivo <- "auto: ollama disponível"
    return(llm_log(o))
  }
  if (is.null(remoto)) {
    llm_sem_provedor(paste0("Modo auto: ", por_que, ", e nenhum provedor remoto configurado (EDUMAPS_LLM_REMOTE_API_KEY)."))
  }
  remoto$resolvido <- TRUE
  remoto$auto <- TRUE
  remoto$motivo <- paste0("auto: ", por_que, "; usando o remoto")
  llm_log(remoto)
}

#' Faz a chamada ao LLM com o fallback do modo `auto`
#'
#' `fn(cfg)` faz a chamada. Se ela falha com o Ollama escolhido pelo `auto` e
#' há remoto, refaz UMA vez no remoto (decisão do developer) e registra o
#' motivo. Erro do cliente (400) não troca de provedor.
#'
#' @return `list(valor, cfg)`: o resultado e a config que respondeu.
#' @keywords internal
llm_chamar <- function(cfg, fn) {
  # Um handler só: com dois (edumaps_client_error e error), o stop(e) do
  # primeiro seria pego pelo segundo, do mesmo tryCatch.
  tryCatch(
    list(valor = fn(cfg), cfg = cfg),
    error = function(e) {
      if (inherits(e, "edumaps_client_error") || !isTRUE(cfg$auto) ||
          !identical(cfg$provider, "ollama") || is.null(cfg$remoto)) stop(e)
      r <- cfg$remoto
      r$resolvido <- TRUE
      r$auto <- TRUE
      r$motivo <- sprintf("auto: o Ollama falhou na chamada (%s); refeito no remoto", conditionMessage(e))
      llm_log(r)
      list(valor = fn(r), cfg = r)
    }
  )
}
