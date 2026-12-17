-- Revert edumaps:folha_agregada from pg

BEGIN;

CREATE OR REPLACE FUNCTION analytics.refresh_salario_rede() RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede_md;
END;
$$;

COMMENT ON FUNCTION analytics.refresh_salario_rede() IS
'Recalcula analytics.mv_salario_rede e analytics.mv_salario_rede_md sem bloquear a leitura (#595). Chamada no fim de cada carga da folha do SIOPE.';

DROP MATERIALIZED VIEW IF EXISTS analytics.mv_folha_mes_municipio;
DROP MATERIALIZED VIEW IF EXISTS analytics.mv_folha_mes;

COMMIT;
