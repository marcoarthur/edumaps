-- Verify edumaps:pdde_eex_pendencia_idx on pg

DO $$
BEGIN
  IF to_regclass('clean.ix_pdde_fnde_repasse_eex_pend') IS NULL THEN
    RAISE EXCEPTION 'pdde_eex_pendencia_idx: falta o índice parcial';
  END IF;
END $$;
