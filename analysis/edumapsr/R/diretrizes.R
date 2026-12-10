#' O que as normas do PDDE dizem sobre uma ação: o método diretrizes-v1 (#839)
#'
#' Peça 2 do épico #837. A ação da escola e os trechos candidatos (os que a
#' busca híbrida achou e TODAS as vedações das normas da ação, montados no
#' backend) vão ao modelo de linguagem, que responde um de três estados:
#'
#' * `ha_base`: um trecho autoriza a despesa;
#' * `ha_vedacao`: um trecho proíbe;
#' * `nao_encontrei`: os trechos não tratam da ação.
#'
#' O modelo só escolhe; as regras que protegem o usuário ficam no código
#' ([diretrizes_validar()]), não no prompt:
#'
#' 1. o trecho citado tem de estar entre os candidatos (o modelo não inventa
#'    dispositivo); estado diferente de `nao_encontrei` sem trecho citado
#'    válido vira `nao_encontrei`;
#' 2. `ha_base` que cita um trecho de vedação vira `ha_vedacao` (o erro
#'    "há base" quando a norma veda é o mais grave do método);
#' 3. `ha_vedacao` sem nenhum trecho de vedação citado vira `nao_encontrei`.
#'
#' A privacidade: com `local_apenas` (o padrão; o Painel pode liberar), a
#' classificação só roda no Ollama local e a descrição da ação não sai do
#' servidor. Sem o Ollama, a resposta é um erro que diz isso.
#'
#' @name diretrizes
#' @keywords internal
NULL

#' A versão do método (a mesma de `EduMaps::Model::Diretrizes::Versao`)
#' @export
diretrizes_versao <- function() "diretrizes-v1"

DIRETRIZES_ESTADOS <- c("ha_base", "ha_vedacao", "nao_encontrei")

diretrizes_prompt_sistema <- function() {
  paste(
    "Você confere se as normas do PDDE (Programa Dinheiro Direto na Escola) permitem ou proíbem uma ação",
    "que a escola quer pagar com o recurso. Use SOMENTE os trechos dados, nunca o que você sabe de fora.",
    "Responda um estado:",
    "- ha_base: um trecho autoriza claramente esse tipo de despesa;",
    "- ha_vedacao: um trecho proíbe essa despesa (leia com atenção os trechos marcados como VEDAÇÃO: pagamento de pessoal, de contas de luz, água, telefone e aluguel, tarifas bancárias, tributos, assistencialismo, servidor público e os itens proibidos);",
    "- nao_encontrei: os trechos não tratam dessa ação (por exemplo, a ação não é uma despesa) ou não dá para decidir.",
    "Se um trecho proíbe a despesa, a resposta é ha_vedacao, mesmo que outro trecho pareça autorizar.",
    "Em `trechos`, liste os identificadores (o que vem entre colchetes, ex.: T3) dos trechos que fundamentam a resposta.",
    "Em `justificativa`, uma frase curta em português, citando o dispositivo.",
    sep = "\n"
  )
}

#' O texto do pedido: a ação e os trechos numerados (T1, T2…)
#' @keywords internal
diretrizes_prompt <- function(acao, candidatos) {
  linhas <- vapply(seq_along(candidatos), function(i) {
    c0 <- candidatos[[i]]
    sprintf("[T%d] %s, %s%s: %s", i, c0$norma, c0$dispositivo,
            if (isTRUE(as.logical(c0$vedacao))) " (VEDAÇÃO)" else "", c0$texto)
  }, "")
  paste0("Ação da escola: ", acao, "\n\nTrechos das normas:\n", paste(linhas, collapse = "\n"))
}

#' As regras duras sobre a resposta do modelo
#'
#' @param resposta `list(estado, trechos, justificativa)` do modelo; `trechos`
#'   são os rótulos T1, T2…
#' @param candidatos a lista dos candidatos (com `id` e `vedacao`).
#' @return `list(estado, citados, justificativa, estado_modelo, regra)`;
#'   `citados` são os `id` dos candidatos; `regra` diz qual regra mudou o
#'   estado (ou `NULL`).
#' @export
diretrizes_validar <- function(resposta, candidatos) {
  estado_modelo <- as.character(resposta$estado %||% "")
  if (!estado_modelo %in% DIRETRIZES_ESTADOS) estado_modelo <- "nao_encontrei"
  rotulos <- toupper(trimws(as.character(unlist(resposta$trechos %||% character()))))
  idx <- suppressWarnings(as.integer(sub("^T", "", rotulos)))
  idx <- unique(idx[!is.na(idx) & idx >= 1L & idx <= length(candidatos)])
  citados <- candidatos[idx]
  veda <- vapply(citados, function(c0) isTRUE(as.logical(c0$vedacao)), TRUE)

  estado <- estado_modelo
  regra <- NULL
  if (estado != "nao_encontrei" && !length(citados)) {
    estado <- "nao_encontrei"; regra <- "sem_trecho_citado"
  } else if (estado == "ha_base" && any(veda)) {
    estado <- "ha_vedacao"; regra <- "base_citando_vedacao"
  } else if (estado == "ha_vedacao" && !any(veda)) {
    estado <- "nao_encontrei"; regra <- "vedacao_sem_trecho_de_vedacao"
  }
  # no nao_encontrei não há citação (o trecho seria lido como fundamento)
  if (estado == "nao_encontrei") citados <- list()
  list(
    estado = estado,
    citados = vapply(citados, function(c0) as.character(c0$id), ""),
    justificativa = if (estado == estado_modelo) as.character(resposta$justificativa %||% "") else "",
    estado_modelo = estado_modelo,
    regra = regra
  )
}

# O "modelo" dos testes e da demonstração: base se a ação divide uma palavra
# longa com um trecho permitido, vedação se com um trecho de vedação
diretrizes_mock <- function(acao, candidatos) {
  palavras <- function(t) unique(Filter(function(w) nchar(w) >= 5, strsplit(tolower(t), "[^[:alpha:]]+")[[1]]))
  pa <- palavras(acao)
  comum <- vapply(candidatos, function(c0) {
    proprio <- sub("^.* … ", "", c0$texto)
    length(intersect(pa, palavras(proprio)))
  }, 1L)
  if (!length(comum) || max(comum) == 0) return(list(estado = "nao_encontrei", trechos = list(), justificativa = "Nenhum trecho trata da ação."))
  i <- which.max(comum)
  list(estado = if (isTRUE(as.logical(candidatos[[i]]$vedacao))) "ha_vedacao" else "ha_base",
       trechos = list(sprintf("T%d", i)), justificativa = sprintf("%s, %s.", candidatos[[i]]$norma, candidatos[[i]]$dispositivo))
}

#' A config do modelo para a classificação
#'
#' Sem `permite_remoto`, só o Ollama local: a config vira `ollama` e o
#' fallback para o remoto sai. O `mock` (testes) passa.
#' @keywords internal
diretrizes_config <- function(config = NULL, permite_remoto = FALSE, sonda = llm_sonda_ollama) {
  cfg <- chat_config(config)
  if (identical(cfg$provider, "mock")) return(llm_resolver(cfg, sonda))
  if (!isTRUE(permite_remoto)) {
    host <- llm_ollama_host()
    modelo <- Sys.getenv("OLLAMA_MODEL", LLM_OLLAMA_MODEL_PADRAO)
    d <- llm_ollama_disponivel(host, sonda)
    if (!isTRUE(d$ok) || !llm_tem_modelo(d$modelos, modelo)) {
      llm_sem_provedor(sprintf(
        "A classificação das normas só roda no modelo local (o Painel não libera o remoto), e o Ollama em %s %s.",
        host, if (!isTRUE(d$ok)) "não responde" else paste("não tem o modelo", modelo)))
    }
    cfg$provider <- "ollama"; cfg$model <- modelo; cfg$url <- host; cfg$api_key <- ""
    cfg$origem <- "local_apenas"
    cfg$resolvido <- TRUE; cfg$auto <- FALSE; cfg$remoto <- NULL
    cfg$motivo <- "local_apenas: a descrição da ação não sai do servidor"
    return(llm_log(cfg))
  }
  llm_resolver(cfg, sonda)
}

#' O raciocínio do modelo local está ligado? (`EDUMAPS_DIRETRIZES_RACIOCINIO`)
#' @keywords internal
diretrizes_raciocinio <- function() Sys.getenv("EDUMAPS_DIRETRIZES_RACIOCINIO", "0") %in% c("1", "true", "sim")

#' A chamada ao modelo (injetável nos testes)
#' @keywords internal
diretrizes_llm <- function(cfg, acao, candidatos) {
  # O raciocínio ("thinking") do qwen3.5 no Ollama custa ~30 s por ação
  # (4.700 caracteres pensados para uma pergunta de uma linha) e a resposta
  # é uma escolha entre três estados. Desligado por padrão
  # (EDUMAPS_DIRETRIZES_RACIOCINIO=1 liga); o efeito no acerto está no
  # relatório de avaliação do método.
  chat <- if (identical(cfg$provider, "ollama") && !diretrizes_raciocinio()) {
    ellmer::chat_openai_compatible(
      model = cfg$model, base_url = chat_provider_url(cfg$url),
      credentials = chat_llm_credenciais(cfg),
      # temperatura 0 e semente fixa: a mesma ação dá a mesma resposta (a
      # avaliação mede o método, não a sorte; duas rodadas sem isso deram
      # 26 e 23 estados certos de 31)
      params = ellmer::params(temperature = 0, seed = 839L),
      api_args = list(reasoning_effort = "none")
    )
  } else chat_llm(cfg)
  chat$set_system_prompt(diretrizes_prompt_sistema())
  tipo <- ellmer::type_object(
    estado = ellmer::type_enum(values = DIRETRIZES_ESTADOS, description = "ha_base, ha_vedacao ou nao_encontrei"),
    trechos = ellmer::type_array(ellmer::type_string(), description = "Os identificadores T1, T2… dos trechos que fundamentam"),
    justificativa = ellmer::type_string("Uma frase curta citando o dispositivo")
  )
  r <- chat$chat_structured(diretrizes_prompt(acao, candidatos), type = tipo, echo = "none")
  r$trechos <- as.list(r$trechos %||% character())
  r
}

#' Classifica uma ação pelos trechos candidatos
#'
#' @param acao a descrição da ação.
#' @param candidatos lista de `list(id, norma, dispositivo, texto, vedacao)`.
#' @param config a config do Painel (`chat_llm_config`), como no Assistente.
#' @param permite_remoto o Painel libera o provedor remoto?
#' @param chamada `(cfg, acao, candidatos) -> list(estado, trechos, justificativa)`.
#' @return `list(estado, citados, justificativa, estado_modelo, regra, versao, llm)`.
#' @export
normas_classificar <- function(acao, candidatos, config = NULL, permite_remoto = FALSE,
                               chamada = diretrizes_llm, sonda = llm_sonda_ollama) {
  acao <- trimws(as.character(acao %||% ""))
  if (!nzchar(acao)) stop_invalid_parameter("acao é obrigatória")
  if (nchar(acao) > 1000L) stop_invalid_parameter("acao com mais de 1000 caracteres")
  # o plumber (simplifyVector) entrega a lista de objetos como data.frame
  if (is.data.frame(candidatos)) {
    candidatos <- lapply(seq_len(nrow(candidatos)), function(i) as.list(candidatos[i, , drop = FALSE]))
  }
  if (!length(candidatos)) {
    return(list(estado = "nao_encontrei", citados = character(), justificativa = "",
                estado_modelo = NULL, regra = "sem_candidatos", versao = diretrizes_versao(), llm = NULL))
  }
  for (c0 in candidatos) {
    if (is.null(c0$id) || is.null(c0$texto)) stop_invalid_parameter("cada candidato precisa de id e texto")
  }
  cfg <- diretrizes_config(config, permite_remoto, sonda)
  r <- if (identical(cfg$provider, "mock")) {
    list(valor = diretrizes_mock(acao, candidatos), cfg = cfg)
  } else {
    llm_chamar(cfg, function(c) chamada(c, acao, candidatos))
  }
  out <- diretrizes_validar(r$valor, candidatos)
  out$citados <- I(out$citados)   # lista no JSON, mesmo com um só
  out$versao <- diretrizes_versao()
  out$llm <- llm_info(r$cfg)
  out
}
