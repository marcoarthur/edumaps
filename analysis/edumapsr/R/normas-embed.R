#' O embedding das normas: o bge-m3, local ou remoto (#839)
#'
#' Peça 2 do épico #837. O mesmo padrão do provedor de LLM (#815,
#' [llm_resolver()]): o Ollama local se ele responde e tem o modelo; senão,
#' um serviço remoto compatível com a API de embeddings da OpenAI; sem
#' nenhum dos dois, um erro que diz o porquê. O modelo é UM só (o vetor de
#' um modelo não se compara com o de outro), e vai junto da resposta, para
#' ser gravado ao lado do vetor.
#'
#' Variáveis:
#' * `EDUMAPS_EMBED_PROVIDER`: `auto` (padrão), `ollama`, `remote` ou `mock`;
#' * `EDUMAPS_EMBED_MODEL` (padrão `bge-m3`): o modelo no Ollama;
#' * `EDUMAPS_EMBED_REMOTE_URL`, `_MODEL` (padrão `BAAI/bge-m3`) e
#'   `_API_KEY`: o remoto (`POST <url>/embeddings`).
#'
#' O nome gravado é o do modelo, sem o provedor: o `bge-m3` do Ollama e o
#' `BAAI/bge-m3` do remoto são o mesmo modelo e viram `bge-m3`.
#'
#' @name normas-embed
#' @keywords internal
NULL

EMBED_DIM <- 1024L
EMBED_MODELO_PADRAO <- "bge-m3"

#' O nome canônico do modelo (o que vai para `embedding_modelo`)
#' @keywords internal
embed_nome_modelo <- function(modelo) {
  m <- tolower(sub(":latest$", "", modelo))
  sub("^.*/", "", m)
}

#' Resolve o provedor do embedding
#'
#' @param sonda a sonda do Ollama (injetada nos testes); a mesma do LLM.
#' @return `list(provider, model, url, api_key, nome, motivo)`.
#' @keywords internal
embed_resolver <- function(sonda = llm_sonda_ollama, local_apenas = FALSE) {
  pedido <- Sys.getenv("EDUMAPS_EMBED_PROVIDER", "auto")
  # #839: o texto da ação sem o Painel liberar o remoto: só o Ollama (o mock
  # dos testes passa)
  if (isTRUE(local_apenas) && !identical(pedido, "mock")) pedido <- "ollama_apenas"
  modelo <- Sys.getenv("EDUMAPS_EMBED_MODEL", EMBED_MODELO_PADRAO)
  host <- llm_ollama_host()
  remoto <- function(motivo) {
    url <- Sys.getenv("EDUMAPS_EMBED_REMOTE_URL", "")
    chave <- Sys.getenv("EDUMAPS_EMBED_REMOTE_API_KEY", "")
    if (!nzchar(url) || !nzchar(chave)) {
      llm_sem_provedor(paste0("Embedding: ", motivo,
        ", e nenhum remoto configurado (EDUMAPS_EMBED_REMOTE_URL e EDUMAPS_EMBED_REMOTE_API_KEY)."))
    }
    m <- Sys.getenv("EDUMAPS_EMBED_REMOTE_MODEL", "BAAI/bge-m3")
    list(provider = "remote", model = m, url = sub("/+$", "", url), api_key = chave,
         nome = embed_nome_modelo(m), motivo = motivo)
  }
  local <- function(motivo) {
    list(provider = "ollama", model = modelo, url = host, api_key = "",
         nome = embed_nome_modelo(modelo), motivo = motivo)
  }
  cfg <- switch(pedido,
    mock = list(provider = "mock", model = "mock", url = "", api_key = "",
                nome = embed_nome_modelo(modelo), motivo = "ambiente: mock"),
    ollama = local("ambiente: ollama"),
    ollama_apenas = {
      d <- llm_ollama_disponivel(host, sonda)
      if (!isTRUE(d$ok) || !llm_tem_modelo(d$modelos, modelo)) {
        llm_sem_provedor(sprintf("Embedding só local (o texto da ação não sai do servidor), e o Ollama em %s %s.",
          host, if (!isTRUE(d$ok)) "não responde" else paste("não tem o modelo", modelo)))
      }
      local("local_apenas: o texto não sai do servidor")
    },
    remote = remoto("ambiente: remoto"),
    {
      d <- llm_ollama_disponivel(host, sonda)
      if (!isTRUE(d$ok)) {
        remoto(sprintf("auto: ollama fora do ar em %s (%s)", host, d$erro %||% "sem resposta"))
      } else if (!llm_tem_modelo(d$modelos, modelo)) {
        remoto(sprintf("auto: modelo %s ausente no Ollama em %s", modelo, host))
      } else {
        local("auto: ollama disponível")
      }
    }
  )
  if (!identical(cfg$provider, "mock")) {
    cat(sprintf("[edumapsAnalytics] embedding: provedor=%s modelo=%s motivo=%s\n",
                cfg$provider, cfg$model, cfg$motivo))
  }
  cfg
}

#' A chamada HTTP de um lote (injetável nos testes)
#'
#' @return lista de vetores numéricos, um por texto, na ordem.
#' @keywords internal
embed_http <- function(cfg, textos) {
  if (identical(cfg$provider, "ollama")) {
    req <- httr2::req_body_json(httr2::request(paste0(cfg$url, "/api/embed")),
                                list(model = cfg$model, input = as.list(textos)))
    corpo <- httr2::resp_body_json(httr2::req_perform(httr2::req_timeout(req, 600)))
    return(lapply(corpo$embeddings, unlist))
  }
  req <- httr2::request(paste0(cfg$url, "/embeddings"))
  req <- httr2::req_auth_bearer_token(req, cfg$api_key)
  req <- httr2::req_body_json(req, list(model = cfg$model, input = as.list(textos)))
  corpo <- httr2::resp_body_json(httr2::req_perform(httr2::req_timeout(req, 600)))
  dados <- corpo$data[order(vapply(corpo$data, function(d) as.integer(d$index %||% 0L), 1L))]
  lapply(dados, function(d) unlist(d$embedding))
}

# O mock: um vetor determinístico por texto (as palavras viram posições),
# de norma 1, para os testes medirem a ordem sem modelo nenhum.
embed_mock <- function(textos) {
  lapply(textos, function(t) {
    v <- numeric(EMBED_DIM)
    for (w in unique(strsplit(tolower(t), "[^[:alnum:]]+")[[1]])) {
      if (!nzchar(w)) next
      i <- (sum(utf8ToInt(w) * seq_along(utf8ToInt(w))) %% EMBED_DIM) + 1L
      v[i] <- v[i] + 1
    }
    if (sum(v) == 0) v[1] <- 1
    v / sqrt(sum(v^2))
  })
}

#' Os embeddings de um vetor de textos
#'
#' Em lotes de `lote`; confere a dimensão (o `vector(1024)` do banco).
#'
#' @param textos character.
#' @param cfg de [embed_resolver()].
#' @param chamada a função `(cfg, textos) -> list(vetores)`.
#' @return `list(modelo, provider, motivo, dim, vetores)`.
#' @export
normas_embed <- function(textos, cfg = embed_resolver(local_apenas = local_apenas), chamada = embed_http,
                         lote = 32L, local_apenas = FALSE) {
  textos <- as.character(unlist(textos))
  if (!length(textos)) stop_invalid_parameter("textos vazio")
  if (any(is.na(textos) | !nzchar(trimws(textos)))) stop_invalid_parameter("texto vazio na lista")
  vetores <- list()
  for (ini in seq(1L, length(textos), by = lote)) {
    parte <- textos[ini:min(length(textos), ini + lote - 1L)]
    v <- if (identical(cfg$provider, "mock")) embed_mock(parte) else chamada(cfg, parte)
    if (length(v) != length(parte)) stop(sprintf("o provedor devolveu %d vetores para %d textos", length(v), length(parte)))
    dims <- unique(lengths(v))
    if (!identical(dims, EMBED_DIM)) {
      stop(sprintf("o modelo %s devolveu vetores de %s dimensões; o banco espera %d",
                   cfg$model, paste(dims, collapse = "/"), EMBED_DIM))
    }
    vetores <- c(vetores, v)
  }
  list(modelo = cfg$nome, provider = cfg$provider, motivo = cfg$motivo,
       dim = EMBED_DIM, vetores = vetores)
}
