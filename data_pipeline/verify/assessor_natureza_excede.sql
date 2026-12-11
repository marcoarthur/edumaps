-- Verify edumaps:assessor_natureza_excede on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint
                  WHERE conrelid = 'clean.assessor_apontes'::regclass AND conname = 'assessor_apontes_sinal_check'
                    AND pg_get_constraintdef(oid) LIKE '%natureza_excede%') THEN
    RAISE EXCEPTION 'o CHECK de clean.assessor_apontes.sinal não aceita natureza_excede';
  END IF;
END $$;
