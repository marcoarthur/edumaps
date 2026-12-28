# R/edubr-versao.R
#
# A versão do eduBR que roda, diante do pino do EduMaps (#1091).
#
# O pino único é `inst/edubr.lock` (tag vX.Y.Z e commit do eduBR), lido pela
# imagem analytic, pelo CI e pelo deploy. Aqui o pacote lê o mesmo arquivo e
# o compara com o eduBR instalado (`RemoteSha`, gravado pelo
# `remotes::install_github`): o `/health` e o rastreio de cada relatório dizem
# qual eduBR produziu o resultado e se é o fixado.

#' Pino do eduBR (`inst/edubr.lock`)
#'
#' @param path caminho do arquivo; o padrão é o instalado com o pacote.
#' @return lista `{tag, commit}` ou `NULL` sem o arquivo.
#' @keywords internal
edubr_lock <- function(path = system.file("edubr.lock", package = "edumapsAnalytics")) {
  if (!nzchar(path) || !file.exists(path)) {
    return(NULL)
  }
  d <- read.dcf(path)
  campo <- function(nome) if (nome %in% colnames(d)) unname(d[1, nome]) else NA_character_
  list(tag = campo("Tag"), commit = campo("Commit"))
}

#' O eduBR instalado diante do pino
#'
#' @param lock pino ([edubr_lock()]).
#' @return lista `{versao, commit, tag_fixada, commit_fixado, confere}`;
#'   `confere` é `TRUE` quando o commit instalado é o do pino, `FALSE` quando
#'   é outro e `NA` quando não dá para saber (eduBR ausente, instalado de um
#'   clone local sem `RemoteSha`, ou sem o pino).
#' @export
edubr_versao_info <- function(lock = edubr_lock()) {
  versao <- edubr_version()
  commit <- if (edubr_available()) {
    sha <- utils::packageDescription("eduBR")$RemoteSha
    if (is.null(sha) || !nzchar(sha)) NA_character_ else sha
  } else {
    NA_character_
  }
  fixado <- lock$commit %||% NA_character_
  list(
    versao = versao,
    commit = commit,
    tag_fixada = lock$tag %||% NA_character_,
    commit_fixado = fixado,
    confere = if (is.na(commit) || is.na(fixado)) NA else identical(commit, fixado)
  )
}
