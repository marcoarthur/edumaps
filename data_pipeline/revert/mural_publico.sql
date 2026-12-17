-- Revert edumaps:mural_publico from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_auditoria;
DROP TABLE IF EXISTS clean.mural_entradas;

COMMIT;
