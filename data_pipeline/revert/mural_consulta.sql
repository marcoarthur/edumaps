-- Revert edumaps:mural_consulta from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_consulta_publica;

COMMIT;
