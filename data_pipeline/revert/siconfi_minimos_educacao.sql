-- Revert edumaps:siconfi_minimos_educacao from pg

BEGIN;

DROP TABLE IF EXISTS clean.siconfi_minimos_educacao;

COMMIT;
