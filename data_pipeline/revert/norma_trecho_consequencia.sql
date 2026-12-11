-- Revert edumaps:norma_trecho_consequencia from pg

BEGIN;

ALTER TABLE clean.norma_trecho DROP COLUMN IF EXISTS consequencia;

COMMIT;
