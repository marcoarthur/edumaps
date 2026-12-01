-- Revert edumaps:pdde_uex from pg

BEGIN;

DROP TABLE IF EXISTS clean.pdde_uex;

COMMIT;
