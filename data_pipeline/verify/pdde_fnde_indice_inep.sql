-- Verify edumaps:pdde_fnde_indice_inep on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.ix_pdde_fnde_repasse_inep') IS NULL THEN
    RAISE EXCEPTION 'índice clean.ix_pdde_fnde_repasse_inep ausente';
  END IF;
END $$;

ROLLBACK;
