#!/usr/bin/env Rscript
# #818: a conferência do Assistente do Censo, À MÃO (o CI não tem modelo).
# Pergunta ao Assistente, com o provedor configurado (EDUMAPS_LLM_* / auto),
# o que os painéis já respondem, e grava o relatório em markdown.
#
#   Rscript inst/scripts/conferencia-assistente.R [INEP] [saida.md]
#
# No Docker local:
#   docker exec edumaps-analytic Rscript /pkg/inst/scripts/conferencia-assistente.R 35211576 /tmp/conf.md
# O padrão é a EMEI Albertina Lindegger (Taubaté/SP), a escola das rodadas.
args <- commandArgs(trailingOnly = TRUE)
inep <- as.integer(if (length(args) >= 1) args[[1]] else 35211576)
saida <- if (length(args) >= 2) args[[2]] else "conferencia-assistente.md"

suppressPackageStartupMessages(library(edumapsAnalytics))
cfg <- edumapsAnalytics:::chat_config()
con <- edumapsAnalytics:::chat_db_connection(cfg)
on.exit(DBI::dbDisconnect(con), add = TRUE)

esc <- DBI::dbGetQuery(con, sprintf(
  "SELECT e.no_entidade, e.co_municipio, e.sg_uf, m.nome_municipio
     FROM clean.censo_escolas e LEFT JOIN clean.malha_municipio m ON m.codigo_ibge::int = e.co_municipio::int
    WHERE e.co_entidade = %d ORDER BY e.nu_ano_censo DESC LIMIT 1", inep))
if (!nrow(esc)) stop("Escola ", inep, " não encontrada no Censo")
contexto <- list(nome_escola = esc$no_entidade, cod_inep = inep, nome_municipio = esc$nome_municipio,
                 cod_municipio = as.integer(esc$co_municipio), sg_uf = esc$sg_uf)

res <- edumapsAnalytics:::conferencia_assistente(con, contexto)
writeLines(edumapsAnalytics:::conferencia_relatorio(res, contexto), saida)
cat(sprintf("\nAcertos: %d de %d. Relatório: %s\n", sum(res$acertou), nrow(res), saida))
