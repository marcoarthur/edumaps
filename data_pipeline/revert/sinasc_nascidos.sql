-- Revert edumaps:sinasc_nascidos from pg

BEGIN;

DROP TABLE IF EXISTS clean.sinasc_nascidos;

COMMIT;
