-- Verify edumaps:assessor_visto on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'clean' AND table_name = 'assessor_apontes' AND column_name = 'visto_em') THEN
    RAISE EXCEPTION 'sem a coluna clean.assessor_apontes.visto_em';
  END IF;
END $$;
