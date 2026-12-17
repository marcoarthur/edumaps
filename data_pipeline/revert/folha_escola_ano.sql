-- Revert edumaps:folha_escola_ano from pg

BEGIN;

CREATE OR REPLACE FUNCTION analytics.refresh_salario_rede() RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede_md;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes;            -- #947
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes_municipio;  -- #947
END;
$$;

DROP FUNCTION IF EXISTS analytics.refresh_folha_escola_ano(integer);
DROP FUNCTION IF EXISTS analytics.refresh_folha_escola_ano_pedaco(integer, integer);
DROP TABLE IF EXISTS analytics.folha_escola_ano;

COMMIT;
