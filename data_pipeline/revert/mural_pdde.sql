-- Revert edumaps:mural_pdde from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_pdde_publico;

COMMIT;
