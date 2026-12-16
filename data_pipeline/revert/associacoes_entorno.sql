-- Revert edumaps:associacoes_entorno from pg
BEGIN;
DROP TABLE clean.associacoes;
DROP TABLE clean.receita_municipio;
COMMIT;
