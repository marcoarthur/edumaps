-- Revert edumaps:diretrizes_consultas from pg

BEGIN;

DROP TABLE IF EXISTS clean.diretrizes_consultas;

COMMIT;
