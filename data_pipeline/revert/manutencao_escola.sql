-- Revert edumaps:manutencao_escola from pg

BEGIN;

DROP TABLE IF EXISTS clean.manutencao_necessidades;
ALTER TABLE clean.inventario_itens DROP COLUMN IF EXISTS conservacao;

COMMIT;
