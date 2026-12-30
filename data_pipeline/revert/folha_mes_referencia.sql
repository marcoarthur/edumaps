-- Revert edumaps:folha_mes_referencia from pg

BEGIN;
DROP VIEW analytics.folha_mes_ref;
COMMIT;
