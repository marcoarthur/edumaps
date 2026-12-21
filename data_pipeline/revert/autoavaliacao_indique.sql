-- Revert edumaps:autoavaliacao_indique from pg

BEGIN;

DROP TABLE IF EXISTS clean.autoavaliacao_prioridades;
DROP TABLE IF EXISTS clean.autoavaliacao_cores;
DROP TABLE IF EXISTS clean.autoavaliacoes;

COMMIT;
