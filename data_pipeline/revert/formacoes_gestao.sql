-- Revert edumaps:formacoes_gestao from pg

BEGIN;

DROP TABLE clean.formacoes_gestao;

COMMIT;
