-- Revert edumaps:folha_equipe from pg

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
  PERFORM analytics.refresh_folha_acumulo();                                -- #1117
END;
$$;

DROP FUNCTION analytics.refresh_folha_equipe(integer);
DROP FUNCTION analytics.refresh_folha_equipe_municipio(integer, text);
DROP FUNCTION analytics.folha_vinculo(text);
DROP FUNCTION analytics.folha_funcao(text, text);
DROP TABLE analytics.folha_equipe_escola;

COMMIT;
