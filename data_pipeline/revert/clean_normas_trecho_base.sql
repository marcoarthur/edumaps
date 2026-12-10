-- Revert edumaps:clean_normas_trecho_base from pg

BEGIN;

ALTER TABLE clean.norma_trecho DROP CONSTRAINT IF EXISTS norma_trecho_base_ou_vedacao;
ALTER TABLE clean.norma_trecho DROP COLUMN IF EXISTS base;

COMMIT;
