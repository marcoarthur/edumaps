-- Verify edumaps:assessor_inclusao_sem_recurso on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint
                  WHERE conrelid = 'clean.assessor_apontes'::regclass AND conname = 'assessor_apontes_sinal_check'
                    AND pg_get_constraintdef(oid) LIKE '%inclusao_sem_recurso%') THEN
    RAISE EXCEPTION 'o CHECK de clean.assessor_apontes.sinal não aceita inclusao_sem_recurso';
  END IF;
END $$;
