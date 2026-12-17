-- Revert edumaps:pdde_eex_pendencia_idx from pg

BEGIN;

DROP INDEX IF EXISTS clean.ix_pdde_fnde_repasse_eex_pend;

COMMIT;
