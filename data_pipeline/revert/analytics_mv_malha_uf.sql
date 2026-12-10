-- Revert edumaps:analytics_mv_malha_uf from pg
BEGIN;

DROP MATERIALIZED VIEW analytics.mv_malha_uf;

COMMIT;
