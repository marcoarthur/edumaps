-- Revert edumaps:pdde_fnde_repasse_inep_idx from pg

BEGIN;

DROP INDEX IF EXISTS clean.ix_pdde_fnde_repasse_inep_ano;

COMMIT;
