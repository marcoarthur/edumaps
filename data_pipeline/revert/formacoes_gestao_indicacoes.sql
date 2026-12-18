-- Revert edumaps:formacoes_gestao_indicacoes from pg

BEGIN;

DROP TABLE clean.formacoes_gestao_indicacoes;

COMMIT;
