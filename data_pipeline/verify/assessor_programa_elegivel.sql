-- Verify edumaps:assessor_programa_elegivel on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint
                  WHERE conrelid = 'clean.assessor_apontes'::regclass AND conname = 'assessor_apontes_sinal_check'
                    AND pg_get_constraintdef(oid) LIKE '%programa_elegivel%') THEN
    RAISE EXCEPTION 'o CHECK de clean.assessor_apontes.sinal não aceita programa_elegivel';
  END IF;
END $$;
