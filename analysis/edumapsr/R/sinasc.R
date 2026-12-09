# #801 (DU-05 da P2/P6): os nascidos vivos por município de residência da mãe,
# ano e mês de nascimento, a partir dos microdados do SINASC (DATASUS).
#
# O arquivo .dbc (DBF comprimido do DATASUS) é baixado para um diretório
# temporário, lido com o read.dbc (GitHub, commit fixo no DESCRIPTION) só
# nas colunas CODMUNRES e DTNASC, contado e APAGADO. O microdado (registro de
# nascimento, dado de saúde) não sai deste processo: a resposta é só a
# contagem.

#' Contagem dos nascidos vivos de um arquivo do SINASC
#'
#' @param url URL do arquivo .dbc no FTP do DATASUS (validada no allowlist
#'   pelo job que chama).
#' @param destdir diretório temporário do download.
#' @param baixar função(url, destino) que grava o arquivo (injetável nos testes).
#' @param ler função(arquivo) que devolve o data.frame do DBF (injetável).
#' @return lista com `arquivo`, `bytes`, `md5`, `registros`, `sem_data`
#'   (registros sem data ou município válidos) e `contagens`
#'   (data.frame codmunres, ano, mes, nascidos).
#' @export
sinasc_contagens <- function(url, destdir = tempdir(),
                             baixar = function(u, d) utils::download.file(u, d, mode = "wb", quiet = TRUE),
                             ler = function(a) read.dbc::read.dbc(a, as.is = TRUE)) {
  if (!is.character(url) || length(url) != 1L || !grepl("\\.dbc$", url, ignore.case = TRUE)) {
    stop_invalid_parameter("url deve ser o endereço de um arquivo .dbc")
  }
  arquivo <- file.path(destdir, basename(url))
  on.exit(unlink(arquivo), add = TRUE)
  # o download.file corta em 60 s por padrão: um .dbc de 15 MB no FTP do
  # DATASUS passa disso ("cannot open URL")
  antes <- options(timeout = max(1800, getOption("timeout")))
  on.exit(options(antes), add = TRUE)
  # o DATASUS publica alguns arquivos com a extensão em maiúsculas
  # (DNSP2018.DBC): sem o .dbc, tenta o .DBC
  ok <- tryCatch({ baixar(url, arquivo); TRUE }, error = function(e) e)
  if (!isTRUE(ok)) {
    alt <- sub("\\.dbc$", ".DBC", url)
    if (identical(alt, url)) stop(ok)
    tryCatch(baixar(alt, arquivo), error = function(e2) stop(ok))
  }
  if (!file.exists(arquivo)) stop("download não gravou ", arquivo)
  bytes <- file.size(arquivo)
  md5 <- unname(tools::md5sum(arquivo))
  d <- ler(arquivo)
  faltam <- setdiff(c("CODMUNRES", "DTNASC"), names(d))
  if (length(faltam)) stop("colunas ausentes no SINASC: ", paste(faltam, collapse = ", "))
  cod <- trimws(as.character(d$CODMUNRES))
  dt <- trimws(as.character(d$DTNASC))
  rm(d)
  ok <- grepl("^[0-9]{6,7}$", cod) & grepl("^[0-9]{8}$", dt)
  cod6 <- substr(cod[ok], 1, 6)
  ano <- as.integer(substr(dt[ok], 5, 8))
  mes <- as.integer(substr(dt[ok], 3, 4))
  valido <- !is.na(mes) & mes >= 1L & mes <= 12L
  contagens <- if (any(valido)) {
    t <- stats::aggregate(list(nascidos = rep(1L, sum(valido))),
                          by = list(codmunres = cod6[valido], ano = ano[valido], mes = mes[valido]), FUN = sum)
    t[order(t$codmunres, t$ano, t$mes), , drop = FALSE]
  } else {
    data.frame(codmunres = character(), ano = integer(), mes = integer(), nascidos = integer())
  }
  rownames(contagens) <- NULL
  list(
    arquivo = basename(url),
    bytes = unname(bytes),
    md5 = md5,
    registros = length(cod),
    sem_data = length(cod) - sum(valido),
    contagens = contagens
  )
}
