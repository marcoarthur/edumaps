#' O que as normas do PDDE dizem sobre uma ação: o método diretrizes-v2 (#839, #840)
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
#' 3. `ha_vedacao` sem nenhum trecho de vedação citado vira `nao_encontrei`;
#' 4. (v2) `ha_base` sem nenhum trecho de base citado vira `nao_encontrei`:
#'    base é o trecho que autoriza um tipo de despesa, curado no manifesto
#'    das normas (o Termo de Doação fala em "doação" e não autoriza nada).
#'
#' E (v2) a checagem de vedação: a resposta que não é `ha_vedacao` passa por
#' uma segunda pergunta ao modelo, só com as vedações: "a ação é um caso de
#' alguma destas?". Se for, a resposta é `ha_vedacao`, citando a vedação
#' (regra `checagem_de_vedacao`). O erro "há base" quando a norma veda é o
#' que o gate da #840 não tolera.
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
diretrizes_versao <- function() "diretrizes-v2"

DIRETRIZES_ESTADOS <- c("ha_base", "ha_vedacao", "nao_encontrei")

diretrizes_prompt_sistema <- function() {
  paste(
    "Você confere se as normas do PDDE (Programa Dinheiro Direto na Escola) permitem ou proíbem uma ação",
    "que a escola quer pagar com o recurso. Use SOMENTE os trechos dados, nunca o que você sabe de fora.",
    "Responda um estado:",
    "- ha_base: um trecho marcado como AUTORIZA permite claramente esse tipo de despesa;",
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
    diretrizes_linha(i, c0)
  }, "")
  paste0("Ação da escola: ", acao, "\n\nTrechos das normas:\n", paste(linhas, collapse = "\n"))
}

diretrizes_e <- function(c0, campo) isTRUE(as.logical(c0[[campo]]))

diretrizes_linha <- function(i, c0) {
  marca <- if (diretrizes_e(c0, "vedacao")) " (VEDAÇÃO)" else if (diretrizes_e(c0, "base")) " (AUTORIZA)" else ""
  sprintf("[T%d] %s, %s%s: %s", i, c0$norma, c0$dispositivo, marca, c0$texto)
}

diretrizes_prompt_sistema_checagem <- function() {
  paste(
    "Você confere se uma ação que a escola quer pagar com o recurso do PDDE é um caso de alguma das PROIBIÇÕES abaixo.",
    "Use SOMENTE os trechos dados. Julgue pelo sentido da despesa (o que se paga, a quem e para quê), não pelas palavras em comum.",
    "Em `trechos`, liste os identificadores (o que vem entre colchetes, ex.: T3) das proibições em que a ação se enquadra;",
    "deixe a lista vazia se nenhuma se aplica. Não force: comprar material, equipamento ou serviço para a própria escola",
    "só é proibido se um trecho disser.",
    "Em `justificativa`, uma frase curta em português, citando o dispositivo.",
    sep = "\n"
  )
}

#' O pedido da checagem: só as vedações, com o número que têm na lista toda
#' @keywords internal
diretrizes_prompt_checagem <- function(acao, candidatos) {
  i <- which(vapply(candidatos, diretrizes_e, TRUE, campo = "vedacao"))
  linhas <- vapply(i, function(k) diretrizes_linha(k, candidatos[[k]]), "")
  paste0("Ação da escola: ", acao, "\n\nProibições das normas:\n", paste(linhas, collapse = "\n"))
}

#' Os rótulos T1, T2… da resposta, como índices válidos dos candidatos
#' @keywords internal
diretrizes_indices <- function(trechos, candidatos) {
  rotulos <- toupper(trimws(as.character(unlist(trechos %||% character()))))
  idx <- suppressWarnings(as.integer(sub("^T", "", rotulos)))
  unique(idx[!is.na(idx) & idx >= 1L & idx <= length(candidatos)])
}

#' A justificativa sem os rótulos internos (T1, T2…)
#'
#' O modelo às vezes escreve "o trecho T2" em vez do dispositivo (#850). Cada
#' rótulo vira "<dispositivo> da <norma>" do candidato; "trecho(s)" antes do
#' rótulo sai, para a frase ficar "o Art. 4º, III da Resolução…". Se sobrar
#' um rótulo que não é de nenhum candidato, a justificativa é descartada: o
#' gestor nunca lê um T9. Só o texto muda; o estado e os citados, não.
#'
#' @param texto a justificativa do modelo.
#' @param candidatos a lista dos candidatos (com `norma` e `dispositivo`).
#' @return o texto sem rótulos, ou "".
#' @export
diretrizes_justificativa <- function(texto, candidatos) {
  texto <- as.character(texto %||% "")
  if (!length(texto) || is.na(texto[1]) || !nzchar(texto[1])) return("")
  texto <- texto[1]
  rotulo <- "\\[?\\b[Tt](\\d+)\\b\\]?"
  if (!grepl(rotulo, texto, perl = TRUE)) return(texto)
  achados <- regmatches(texto, gregexpr(rotulo, texto, perl = TRUE))[[1]]
  idx <- as.integer(sub("^\\[?[Tt](\\d+)\\]?$", "\\1", achados))
  if (any(is.na(idx) | idx < 1L | idx > length(candidatos))) return("")
  texto <- gsub("\\b[Tt]rechos?\\s+(?=\\[?\\b[Tt]\\d+\\b)", "", texto, perl = TRUE)
  m <- gregexpr(rotulo, texto, perl = TRUE)
  regmatches(texto, m) <- list(vapply(idx, function(i) {
    c0 <- candidatos[[i]]
    sprintf("%s da %s", c0$dispositivo, c0$norma)
  }, ""))
  texto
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
  citados <- candidatos[diretrizes_indices(resposta$trechos, candidatos)]
  veda <- vapply(citados, diretrizes_e, TRUE, campo = "vedacao")
  base <- vapply(citados, diretrizes_e, TRUE, campo = "base")

  estado <- estado_modelo
  regra <- NULL
  if (estado != "nao_encontrei" && !length(citados)) {
    estado <- "nao_encontrei"; regra <- "sem_trecho_citado"
  } else if (estado == "ha_base" && any(veda)) {
    estado <- "ha_vedacao"; regra <- "base_citando_vedacao"
  } else if (estado == "ha_vedacao" && !any(veda)) {
    estado <- "nao_encontrei"; regra <- "vedacao_sem_trecho_de_vedacao"
  } else if (estado == "ha_base" && !any(base)) {
    estado <- "nao_encontrei"; regra <- "base_sem_trecho_de_base"
  }
  # no nao_encontrei não há citação (o trecho seria lido como fundamento)
  if (estado == "nao_encontrei") citados <- list()
  list(
    estado = estado,
    citados = vapply(citados, function(c0) as.character(c0$id), ""),
    justificativa = if (estado == estado_modelo) diretrizes_justificativa(resposta$justificativa, candidatos) else "",
    estado_modelo = estado_modelo,
    regra = regra
  )
}

#' A checagem de vedação sobre a resposta validada
#'
#' @param out o que [diretrizes_validar()] devolveu.
#' @param resposta `list(trechos, justificativa)` da checagem.
#' @return `out`, virado `ha_vedacao` se a checagem citou uma vedação, com
#'   `checagem = list(feita, citados)`.
#' @keywords internal
diretrizes_aplicar_checagem <- function(out, resposta, candidatos) {
  idx <- diretrizes_indices(resposta$trechos, candidatos)
  idx <- idx[vapply(candidatos[idx], diretrizes_e, TRUE, campo = "vedacao")]
  ids <- vapply(candidatos[idx], function(c0) as.character(c0$id), "")
  out$checagem <- list(feita = TRUE, citados = I(ids))
  if (length(ids)) {
    out$estado <- "ha_vedacao"
    out$citados <- ids
    out$regra <- "checagem_de_vedacao"
    out$justificativa <- diretrizes_justificativa(resposta$justificativa, candidatos)
  }
  out
}

# A checagem do mock: as vedações que dividem uma palavra longa com a ação
diretrizes_mock_checagem <- function(acao, candidatos) {
  palavras <- function(t) unique(Filter(function(w) nchar(w) >= 5, strsplit(tolower(t), "[^[:alpha:]]+")[[1]]))
  pa <- palavras(acao)
  i <- which(vapply(candidatos, function(c0) diretrizes_e(c0, "vedacao") &&
                      length(intersect(pa, palavras(sub("^.* … ", "", c0$texto)))) > 0, TRUE))
  list(trechos = as.list(sprintf("T%d", i)), justificativa = if (length(i)) "Vedação." else "")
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
  list(estado = if (diretrizes_e(candidatos[[i]], "vedacao")) "ha_vedacao" else "ha_base",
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

#' O chat do modelo para as diretrizes
#' @keywords internal
diretrizes_chat <- function(cfg) {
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
  chat
}

#' A chamada ao modelo (injetável nos testes)
#' @keywords internal
diretrizes_llm <- function(cfg, acao, candidatos) {
  chat <- diretrizes_chat(cfg)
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

#' A checagem de vedação (injetável nos testes)
#' @keywords internal
diretrizes_llm_checagem <- function(cfg, acao, candidatos) {
  chat <- diretrizes_chat(cfg)
  chat$set_system_prompt(diretrizes_prompt_sistema_checagem())
  tipo <- ellmer::type_object(
    trechos = ellmer::type_array(ellmer::type_string(), description = "Os identificadores T1, T2… das proibições em que a ação se enquadra; vazia se nenhuma"),
    justificativa = ellmer::type_string("Uma frase curta citando o dispositivo")
  )
  r <- chat$chat_structured(diretrizes_prompt_checagem(acao, candidatos), type = tipo, echo = "none")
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
#' @param checagem `(cfg, acao, candidatos) -> list(trechos, justificativa)`: a
#'   checagem de vedação, feita quando a resposta não é `ha_vedacao`.
#' @return `list(estado, citados, justificativa, estado_modelo, regra, checagem, versao, llm)`.
#' @export
normas_classificar <- function(acao, candidatos, config = NULL, permite_remoto = FALSE,
                               chamada = diretrizes_llm, checagem = diretrizes_llm_checagem,
                               sonda = llm_sonda_ollama) {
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
  out$checagem <- list(feita = FALSE, citados = I(character()))
  if (out$estado != "ha_vedacao" && any(vapply(candidatos, diretrizes_e, TRUE, campo = "vedacao"))) {
    rc <- if (identical(cfg$provider, "mock")) {
      list(valor = diretrizes_mock_checagem(acao, candidatos))
    } else {
      llm_chamar(r$cfg, function(c) checagem(c, acao, candidatos))
    }
    out <- diretrizes_aplicar_checagem(out, rc$valor, candidatos)
  }
  out$citados <- I(out$citados)   # lista no JSON, mesmo com um só
  out$versao <- diretrizes_versao()
  out$llm <- llm_info(r$cfg)
  out
}
