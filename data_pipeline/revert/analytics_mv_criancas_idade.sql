-- Revert edumaps:analytics_mv_criancas_idade from pg
BEGIN;

CREATE OR REPLACE FUNCTION analytics.refresh_views_ingestao() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_mobilidade_escola;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_acessibilidade_saude;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_esforco_fiscal_educacao;
END $$;

DROP MATERIALIZED VIEW analytics.mv_criancas_idade;

COMMIT;
