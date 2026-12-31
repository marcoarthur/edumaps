-- Revert edumaps:folha_acumulo from pg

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
  PERFORM analytics.refresh_folha_escola_ano();                             -- #963 (depois das de cima)
END;
$$;

DROP FUNCTION analytics.refresh_folha_acumulo(integer);
DROP FUNCTION analytics.refresh_folha_acumulo_pedaco(integer, text);
DROP TABLE analytics.folha_acumulo_rede;
DROP TABLE clean.folha_acumulo_pessoa;

COMMIT;
