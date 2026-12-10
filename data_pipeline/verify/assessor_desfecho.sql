-- Verify edumaps:assessor_desfecho on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'clean' AND table_name = 'assessor_apontes' AND column_name = 'dados_sha') THEN
    RAISE EXCEPTION 'sem a coluna clean.assessor_apontes.dados_sha';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'clean' AND table_name = 'assessor_apontes' AND column_name = 'desfecho') THEN
    RAISE EXCEPTION 'sem a coluna clean.assessor_apontes.desfecho';
  END IF;
END $$;
