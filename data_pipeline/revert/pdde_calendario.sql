-- Revert edumaps:pdde_calendario from pg

BEGIN;

DROP TABLE IF EXISTS analytics.pdde_calendario;

COMMIT;
