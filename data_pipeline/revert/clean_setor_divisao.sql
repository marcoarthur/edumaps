-- Revert edumaps:clean_setor_divisao from pg
BEGIN;

DROP MATERIALIZED VIEW analytics.mv_divisao_municipio;
DROP TABLE clean.setor_divisao;

COMMIT;
