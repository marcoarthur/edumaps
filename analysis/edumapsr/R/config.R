#' Analytics service configuration
#'
#' Centraliza as configurações de infraestrutura utilizadas pelo serviço
#' analítico. O restante da camada analítica não deve conhecer diretamente
#' detalhes de ambiente, como o nome do serviço PostgreSQL.
#'
#' @return Lista contendo as configurações efetivas do serviço analítico.
#'
#' @keywords internal
analytics_config <- function() {
  list(
    db_service = Sys.getenv(
      "EDUMAPS_ANALYTICS_DB_SERVICE",
      unset = "edumaps_local"
    ),
    output_schema = Sys.getenv(
      "EDUMAPS_ANALYTICS_OUTPUT_SCHEMA",
      unset = "analytics"
    )
  )
}

#' Open the analytics database connection
#'
#' Creates a PostgreSQL connection using the database service configured
#' for the analytics application. Database infrastructure configuration is
#' intentionally kept outside individual analysis functions.
#'
#' @return A DBI database connection.
#'
#' @keywords internal
analytics_db_connection <- function() {
  config <- analytics_config()

  DBI::dbConnect(
    RPostgres::Postgres(),
    service = config$db_service
  )
}

#' Chat configuration
#'
#' Configurações do Assistente do Censo (chat NL->SQL). Ficam centralizadas
#' aqui para o restante da camada analítica não conhecer detalhes de ambiente.
#' A conexão de chat usa um serviço PostgreSQL dedicado e somente-leitura
#' (role `edumaps_leitor`), garantido no banco e não apenas por convenção.
#'
#' `override` (opcional) permite sobrepor campos a partir do Painel de
#' Configuração: o backend lê a AppConfig global e injeta `{api_key, provider,
#' model, url}` no payload de `/ask`. Campos de `override` presentes e não
#' vazios têm prioridade; os demais permanecem nos valores de ambiente
#' (`EDUMAPS_LLM_*`), de modo que uma instalação sem Painel de Configuração
#' configurado continua funcionando como antes.
#'
#' @param override lista opcional com zero ou mais de `api_key`, `provider`,
#'   `model`, `url`.
#'
#' @return Lista com as configurações do chat.
#'
#' @keywords internal
chat_config <- function(override = NULL) {
  # #815: sem escolha, o padrão é "auto" (o Ollama local, senão o remoto)
  provider <- Sys.getenv("EDUMAPS_LLM_PROVIDER", "auto")
  cfg <- list(
    db_service = Sys.getenv("EDUMAPS_CHAT_DB_SERVICE", "edumaps_leitor"),
    provider = provider,
    model = Sys.getenv("EDUMAPS_LLM_MODEL", llm_padrao_modelo(provider)),
    url = Sys.getenv("EDUMAPS_LLM_URL", llm_padrao_url(provider)),
    api_key = Sys.getenv("EDUMAPS_LLM_API_KEY", ""),
    max_rows = as.integer(Sys.getenv("EDUMAPS_CHAT_MAX_ROWS", "200")),
    # Motor de conversa: "tool" (tool-calling em 2 turnos; padrão) ou "single"
    # (1 turno: o modelo devolve o SQL e nós executamos + resumimos). O Groq
    # free (TPM 8k) não comporta 2 turnos com o dicionário no system prompt.
    engine = Sys.getenv(
      "EDUMAPS_CHAT_ENGINE",
      if (identical(provider, "groq")) "single" else "tool"
    ),
    # #815: de onde veio a escolha do provedor (vai no motivo do log)
    origem = if (nzchar(Sys.getenv("EDUMAPS_LLM_PROVIDER", ""))) "ambiente" else "padrão"
  )

  if (is.list(override) && length(override)) {
    for (n in intersect(names(override), names(cfg))) {
      val <- override[[n]]
      if (!is.null(val) && !identical(val, "")) cfg[[n]] <- val
    }
    # engine é derivado do provider efetivo — recalcula se o override mudou o
    # provider (compara contra cfg$provider já sobreposto, não a env).
    if (!is.null(override[["provider"]]) &&
        !identical(override[["provider"]], "") &&
        identical(override[["provider"]], cfg$provider)) {
      cfg$engine <- Sys.getenv(
        "EDUMAPS_CHAT_ENGINE",
        if (identical(cfg$provider, "groq")) "single" else "tool"
      )
      cfg$origem <- "painel"
      # #822: o Painel trocou o provedor sem dizer o modelo nem a URL: os
      # padrões são os do provedor NOVO (sem isso, o gemini do Painel ia com
      # o modelo e a URL do auto/Ollama do ambiente e dava HTTP 404)
      if (!identical(override[["provider"]], provider)) {
        if (is.null(override[["model"]]) || identical(override[["model"]], "")) cfg$model <- llm_padrao_modelo(cfg$provider)
        if (is.null(override[["url"]]) || identical(override[["url"]], "")) cfg$url <- llm_padrao_url(cfg$provider)
      }
    }
  }

  cfg
}

#' Open the chat read-only database connection
#'
#' Conexão usada exclusivamente pela ferramenta `run_sql` do chat. A role
#' `edumaps_leitor` é read-only no banco (transaction_read_only + grants de
#' SELECT apenas em clean/analytics), então mesmo um SQL malicioso gerado pelo
#' modelo não consegue escrever — a segurança efetiva é do banco, não do R.
#'
#' @return A DBI database connection (read-only).
#'
#' @keywords internal
chat_db_connection <- function(cfg = NULL) {
  if (is.null(cfg)) cfg <- chat_config()

  DBI::dbConnect(
    RPostgres::Postgres(),
    service = cfg$db_service
  )
}
