-- Revert edumaps:mural_documento from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_documento_publico;

COMMIT;
