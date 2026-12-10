-- Verify edumaps:pdde_fnde_repasse_inep_idx on pg

DO $$
BEGIN
  IF to_regclass('clean.ix_pdde_fnde_repasse_inep_ano') IS NULL THEN
    RAISE EXCEPTION 'sem o índice clean.ix_pdde_fnde_repasse_inep_ano';
  END IF;
END $$;
