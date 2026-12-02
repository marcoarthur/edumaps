-- Revert edumaps:siconfi_execucao_educacao from pg

BEGIN;

DROP TABLE IF EXISTS clean.siconfi_execucao_educacao;

COMMIT;
