-- Revert edumaps:pdde_fnde_indice_inep from pg

BEGIN;

DROP INDEX IF EXISTS clean.ix_pdde_fnde_repasse_inep;

COMMIT;
