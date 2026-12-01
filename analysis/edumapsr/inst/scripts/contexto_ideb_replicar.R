# inst/scripts/contexto_ideb_replicar.R
# #696 (épico #689): replica, fora da plataforma, a síntese do contexto do IDEB
# de uma rede municipal a partir da base de análise pública do EduMaps. O
# exemplo é São José dos Campos (SP), a rede do TGI de Iago Epifânio
# (FFLCH-USP, 2025).
#
# Uso:
#   Rscript inst/scripts/contexto_ideb_replicar.R [URL_DA_API] [UF] [CODIGO_IBGE] [ETAPA]
#   Rscript inst/scripts/contexto_ideb_replicar.R http://localhost:8080 SP 3549904 anos_finais
#
# O script baixa a base de análise da UF com os blocos desempenho, inse,
# docencia e contexto, filtra a rede municipal e chama contexto_ideb_sintese().
# Os coeficientes batem com os da plataforma; os limites do intervalo podem
# diferir na segunda casa (o gerador do bootstrap é outro).

args <- commandArgs(trailingOnly = TRUE)
api <- if (length(args) >= 1) args[[1]] else "http://localhost:8080"
uf <- if (length(args) >= 2) args[[2]] else "SP"
ibge <- if (length(args) >= 3) args[[3]] else "3549904"
etapa <- if (length(args) >= 4) args[[4]] else "anos_finais"

# De dentro do repositório (analysis/edumapsr), usa o código daqui; fora
# dele, o pacote instalado.
suppressPackageStartupMessages({
  if (file.exists("DESCRIPTION") && requireNamespace("pkgload", quietly = TRUE)) pkgload::load_all(".", quiet = TRUE)
  else library(edumapsAnalytics)
})

url <- sprintf("%s/api/base-analise/csv?uf=%s&codigo_ibge=%s&blocos=desempenho,inse,docencia,contexto", api, uf, ibge)
arq <- tempfile(fileext = ".csv")
utils::download.file(url, arq, quiet = TRUE)
base <- utils::read.csv2(arq, fileEncoding = "UTF-8-BOM", stringsAsFactors = FALSE)

dados <- contexto_ideb_de_base(base, ibge, etapa)
cat(sprintf("Rede %s, %s: %d escolas com IDEB\n\n", ibge, etapa, nrow(dados)))
print(contexto_ideb_sintese(dados), row.names = FALSE)
