-- Revert edumaps:manutencao_natureza_diretrizes from pg

BEGIN;

ALTER TABLE clean.diretrizes_consultas DROP COLUMN IF EXISTS necessidade_id;
ALTER TABLE clean.manutencao_necessidades DROP COLUMN IF EXISTS natureza;

COMMIT;
