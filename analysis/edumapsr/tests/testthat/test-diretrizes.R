# #839/#840: a classificação diretrizes-v2. As regras duras sobre a resposta do
# modelo (o trecho citado tem de estar entre os candidatos; a base que cita
# vedação vira vedação; a vedação sem trecho de vedação vira "não
# encontrei"), a privacidade (sem o Painel liberar, só o Ollama local) e o
# mock. Sem rede: a chamada e a sonda são injetadas.

cand <- list(
  list(id = "n15#12", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Art. 4º, III",
       texto = "Os recursos … III - na aquisição de material de consumo;", vedacao = FALSE, base = TRUE),
  list(id = "n15#21", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Art. 4º, § 2º, II",
       texto = "§ 2º. É vedada a aplicação dos recursos … em: … II - gastos com pessoal;", vedacao = TRUE, base = FALSE),
  list(id = "n15#90", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Anexo IV",
       texto = "ANEXO IV TERMO DE DOAÇÃO … faz a doação dos bens", vedacao = FALSE, base = FALSE),
  list(id = "n15#22", norma = "Resolução CD/FNDE nº 15/2021", dispositivo = "Art. 4º, § 2º, III, d",
       texto = "§ 2º. É vedada a aplicação dos recursos … d) despesa de caráter assistencialista.", vedacao = TRUE, base = FALSE)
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

test_that("a base sem trecho de base é não encontrei (v2)", {
  r <- v("ha_base", list("T3"))
  expect_equal(r$estado, "nao_encontrei")
  expect_equal(r$regra, "base_sem_trecho_de_base")
  expect_equal(r$citados, character())
  expect_equal(v("ha_base", list("T1", "T3"))$estado, "ha_base", info = "um trecho de base basta")
})

test_that("a checagem de vedação vira a resposta (v2)", {
  ap <- function(out, trechos) edumapsAnalytics:::diretrizes_aplicar_checagem(out, list(trechos = trechos, justificativa = "assistencialista"), cand)
  r <- ap(v("ha_base", list("T1")), list("T4"))
  expect_equal(r$estado, "ha_vedacao")
  expect_equal(r$citados, "n15#22")
  expect_equal(r$regra, "checagem_de_vedacao")
    expect_equal(r$estado_modelo, "ha_base", info = "o mock citou o Termo de Doação; a regra 4 e a checagem")
  expect_equal(r$estado_modelo, "ha_base")
  expect_equal(r$justificativa, "assistencialista")
  expect_equal(as.character(r$checagem$citados), "n15#22")
  r2 <- ap(v("ha_base", list("T1")), list("T1", "T3", "T9"))
  expect_equal(r2$estado, "ha_base", info = "a checagem só vale citando vedação")
  expect_true(r2$checagem$feita)
  expect_equal(ap(v("nao_encontrei", list()), list("T2"))$estado, "ha_vedacao", info = "o não encontrei também passa pela checagem")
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
    checou <- NULL
    checagem <- function(cfg, acao, c) { checou <<- cfg; list(trechos = list(), justificativa = "") }
    capture.output(r <- normas_classificar("compra de papel", cand, chamada = chamada, checagem = checagem, sonda = sonda_ok))
    expect_equal(checou$provider, "ollama", info = "a checagem no mesmo modelo local")
    expect_true(r$checagem$feita)
    expect_equal(r$estado, "ha_base")
    expect_equal(usado$provider, "ollama")
    expect_null(usado$remoto, info = "sem o fallback para o remoto")
    expect_equal(r$llm$provider, "ollama")
    expect_match(r$llm$motivo, "local_apenas")
    expect_equal(r$versao, "diretrizes-v2")

    edumapsAnalytics:::llm_limpar_cache()
    expect_error(capture.output(normas_classificar("compra de papel", cand, chamada = chamada, sonda = sonda_fora)),
                 "só roda no modelo local", class = "chat_provider_error")
    edumapsAnalytics:::llm_limpar_cache()
    capture.output(r2 <- normas_classificar("compra de papel", cand, permite_remoto = TRUE, chamada = chamada, checagem = checagem, sonda = sonda_fora))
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
    r <- normas_classificar("doação de cobertores, assistencialista", cand)
    expect_equal(r$estado, "ha_vedacao", info = "o mock da checagem")
    expect_equal(r$regra, "checagem_de_vedacao")
    expect_equal(r$estado_modelo, "ha_base", info = "o mock citou o Termo de Doação; a regra 4 e a checagem")
    expect_false(normas_classificar("pagamento de gastos com pessoal", cand)$checagem$feita, info = "a vedação não passa pela checagem")
    df <- data.frame(id = c("a", "b"), norma = "N", dispositivo = c("Art. 1º", "Art. 2º"),
                     texto = c("aquisição de material", "É vedada … gastos com pessoal"), vedacao = c(FALSE, TRUE), base = c(TRUE, FALSE))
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
  expect_match(p, "\\[T1\\] [^\n]*Art. 4º, III \\(AUTORIZA\\): ")
  expect_false(grepl("\\[T3\\][^\n]*(AUTORIZA|VEDAÇÃO)", p), info = "o Termo de Doação sem marca")
  pc <- edumapsAnalytics:::diretrizes_prompt_checagem("doar cobertores", cand)
  expect_match(pc, "\\[T2\\] .*\\[T4\\] ")
  expect_false(grepl("\\[T1\\]|\\[T3\\]", pc), info = "a checagem só vê as vedações, com o número da lista toda")
})

test_that("o raciocínio do modelo local desligado por padrão", {
  com_env_dir(list(), {
    expect_false(edumapsAnalytics:::diretrizes_raciocinio())
    Sys.setenv(EDUMAPS_DIRETRIZES_RACIOCINIO = "1")
    on.exit(Sys.unsetenv("EDUMAPS_DIRETRIZES_RACIOCINIO"), add = TRUE)
    expect_true(edumapsAnalytics:::diretrizes_raciocinio())
  })
})
