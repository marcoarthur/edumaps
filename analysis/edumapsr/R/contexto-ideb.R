#' O que pesa no IDEB da rede (#691, épico #689)
#'
#' Refaz, a partir da base com uma linha por escola, a síntese de correlações
#' do contexto do IDEB (`contexto-v2`, `docs/analises/contexto-do-ideb.md`):
#' para cada fator, o Spearman com o IDEB dentro da rede, o Pearson, o
#' intervalo de 95% por bootstrap (reamostragem dos pares de postos), o tipo
#' (positiva, negativa ou nula, quando o intervalo cruza o zero), a força e se
#' a direção confirma a literatura. É a síntese do TGI de Epifânio (2025) para
#' qualquer rede.
#'
#' Os números do bootstrap dependem do gerador; a semente fixa os torna
#' repetíveis no R. O backend usa o seu próprio gerador determinístico, por
#' isso os limites do intervalo podem diferir na segunda casa.
#'
#' @param dados data.frame com a coluna `ideb` e uma coluna por fator.
#' @param esperado vetor nomeado com a direção esperada de cada fator (+1/-1).
#' @param min_escolas mínimo de escolas com IDEB e fator (padrão 15).
#' @param reps reamostragens do bootstrap (padrão 1000).
#' @param seed semente do bootstrap.
#' @return data.frame com fator, n, rho, pearson, ic_inf, ic_sup, tipo,
#'   forca e confirma.
#' @export
contexto_ideb_sintese <- function(dados, esperado = contexto_ideb_esperado(),
                                  min_escolas = 15, reps = 1000, seed = 691) {
  stopifnot(is.data.frame(dados), "ideb" %in% names(dados))
  fatores <- intersect(names(esperado), names(dados))
  linhas <- lapply(fatores, function(f) {
    ok <- !is.na(dados[[f]]) & !is.na(dados$ideb)
    n <- sum(ok)
    vazio <- data.frame(fator = f, n = n, rho = NA_real_, pearson = NA_real_,
                        ic_inf = NA_real_, ic_sup = NA_real_, tipo = "sem_dado",
                        forca = NA_character_, confirma = NA,
                        rho_parcial = NA_real_, ic_parcial_inf = NA_real_, ic_parcial_sup = NA_real_,
                        n_parcial = NA_integer_, tipo_parcial = NA_character_,
                        no_limite = NA, no_limite_parcial = NA, stringsAsFactors = FALSE)
    if (n < min_escolas) return(vazio)
    x <- dados[[f]][ok]
    y <- dados$ideb[ok]
    rx <- rank(x)
    ry <- rank(y)
    rho <- suppressWarnings(stats::cor(rx, ry))
    if (is.na(rho)) { vazio$tipo <- "sem_variacao"; return(vazio) }
    set.seed(seed)
    boot <- replicate(reps, {
      k <- sample.int(n, n, replace = TRUE)
      suppressWarnings(stats::cor(rx[k], ry[k]))
    })
    ic <- stats::quantile(boot, c(0.025, 0.975), na.rm = TRUE, names = FALSE)
    tipo <- if (ic[1] <= 0 && ic[2] >= 0) "nula" else if (rho > 0) "positiva" else "negativa"
    forca <- if (tipo == "nula") NA_character_ else
      if (abs(rho) < 0.3) "fraca" else if (abs(rho) < 0.5) "moderada" else "forte"
    par <- contexto_ideb_parcial(dados, f, tipo, rho, min_escolas, reps, seed)
    data.frame(fator = f, n = n, rho = round(rho, 2), pearson = round(stats::cor(x, y), 2),
               ic_inf = round(ic[1], 2), ic_sup = round(ic[2], 2), tipo = tipo, forca = forca,
               confirma = if (tipo == "nula") NA else sign(rho) == esperado[[f]],
               rho_parcial = par$rho, ic_parcial_inf = par$ic[1], ic_parcial_sup = par$ic[2],
               n_parcial = par$n, tipo_parcial = par$tipo,
               no_limite = contexto_ideb_no_limite(round(ic, 2)), no_limite_parcial = contexto_ideb_no_limite(par$ic),
               stringsAsFactors = FALSE)
  })
  do.call(rbind, linhas)
}

#' Direção esperada pela literatura de cada fator do contexto do IDEB
#' @return vetor nomeado (+1 sobe com o IDEB, -1 desce).
#' @export
contexto_ideb_esperado <- function() {
  c(renda_media = 1, pct_preta = -1, pct_analfabeto_15mais = -1, pct_esgoto_inadequado = -1,
    inse = 1, pct_brancos_matricula = 1, distorcao = -1,
    pct_doc_licenciatura = 1, infraestrutura = 1)
}

#' Monta, a partir da base de análise do EduMaps, as colunas da síntese do contexto do IDEB (#696)
#'
#' A base de análise (`/base-analise`, uma UF por vez) traz o IDEB (bloco
#' desempenho), o INSE (bloco inse), a licenciatura (bloco docencia) e o bloco
#' "Contexto do IDEB" (território do setor, raça na matrícula, distorção e
#' infraestrutura). Esta função filtra a rede municipal de um município e
#' devolve um data.frame com as colunas que `contexto_ideb_sintese()` espera.
#'
#' @param base data.frame da base de análise (ex.: `read.csv2()` do CSV baixado).
#' @param codigo_ibge código IBGE do município (7 dígitos).
#' @param etapa "anos_iniciais" ou "anos_finais".
#' @return data.frame com `ideb` e os fatores, só das escolas da rede com IDEB na etapa.
#' @export
contexto_ideb_de_base <- function(base, codigo_ibge, etapa = c("anos_iniciais", "anos_finais")) {
  etapa <- match.arg(etapa)
  suf <- if (etapa == "anos_iniciais") "ai" else "af"
  col <- function(nome) if (nome %in% names(base)) base[[nome]] else rep(NA_real_, nrow(base))
  rede <- base[as.character(base$codigo_ibge) == as.character(codigo_ibge) & base$rede == "Municipal", , drop = FALSE]
  base <- rede
  dados <- data.frame(
    ideb = as.numeric(col(paste0("ideb_", suf))),
    renda_media = as.numeric(col("renda_media_responsavel_setor")),
    pct_preta = as.numeric(col("pct_preta_setor")),
    pct_analfabeto_15mais = as.numeric(col("pct_analfabeto_15mais_setor")),
    pct_esgoto_inadequado = as.numeric(col("pct_esgoto_inadequado_setor")),
    inse = as.numeric(col("inse_media")),
    pct_brancos_matricula = as.numeric(col("pct_brancos_matricula")),
    distorcao = as.numeric(col(paste0("distorcao_", suf))),
    pct_doc_licenciatura = as.numeric(col("prop_licenciatura")),
    infraestrutura = as.numeric(col("infraestrutura_contexto"))
  )
  dados[!is.na(dados$ideb), , drop = FALSE]
}

# #707 (CX-02 da P4): a correlação parcial de Spearman do fator com o IDEB,
# controlando o INSE da escola, e o tipo (resiste, some, inverte, nula_antes,
# sem_dado), como no backend (contexto-v3).
contexto_ideb_parcial <- function(dados, f, tipo_simples, rho, min_escolas = 15, reps = 1000, seed = 691) {
  sem <- list(rho = NA_real_, ic = c(NA_real_, NA_real_), n = NA_integer_, tipo = NA_character_)
  if (f == "inse" || !"inse" %in% names(dados)) return(sem)
  ok <- !is.na(dados[[f]]) & !is.na(dados$ideb) & !is.na(dados$inse)
  n <- sum(ok)
  if (n < min_escolas) return(list(rho = NA_real_, ic = c(NA_real_, NA_real_), n = n, tipo = "sem_dado"))
  rx <- rank(dados[[f]][ok]); ry <- rank(dados$ideb[ok]); rz <- rank(dados$inse[ok])
  parc <- function(a, b, c) {
    xy <- stats::cor(a, b); xz <- stats::cor(a, c); yz <- stats::cor(b, c)
    d <- (1 - xz^2) * (1 - yz^2)
    if (is.na(d) || d <= 1e-12) return(NA_real_)
    (xy - xz * yz) / sqrt(d)
  }
  p <- suppressWarnings(parc(rx, ry, rz))
  if (is.na(p)) return(list(rho = NA_real_, ic = c(NA_real_, NA_real_), n = n, tipo = "sem_dado"))
  set.seed(seed + 1)
  boot <- replicate(reps, { k <- sample.int(n, n, replace = TRUE); suppressWarnings(parc(rx[k], ry[k], rz[k])) })
  ic <- stats::quantile(boot, c(0.025, 0.975), na.rm = TRUE, names = FALSE)
  cruza <- ic[1] <= 0 && ic[2] >= 0
  tipo <- if (tipo_simples == "nula") "nula_antes" else if (cruza) "some" else if (sign(p) == sign(rho)) "resiste" else "inverte"
  list(rho = round(p, 2), ic = round(ic, 2), n = n, tipo = tipo)
}

#' O intervalo encosta no zero (#708): uma ponta a menos de 0,03 do zero; o
#' tipo pode mudar com outra reamostragem.
#' @param ic vetor c(inferior, superior).
#' @return TRUE, FALSE, ou NA sem intervalo.
#' @export
contexto_ideb_no_limite <- function(ic) {
  if (length(ic) < 2 || any(is.na(ic))) return(NA)
  min(abs(ic)) < 0.03
}
