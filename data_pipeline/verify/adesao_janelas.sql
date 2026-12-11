-- Verify edumaps:adesao_janelas on pg

DO $$
BEGIN
  PERFORM id, programa, inicio, fim, aviso_url, observacao, tp_dependencia, co_municipio, definido_por, definido_em
    FROM clean.adesao_janelas WHERE false;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint
                  WHERE conrelid = 'clean.assessor_apontes'::regclass AND conname = 'assessor_apontes_sinal_check'
                    AND pg_get_constraintdef(oid) LIKE '%adesao_aberta%') THEN
    RAISE EXCEPTION 'o CHECK de clean.assessor_apontes.sinal não aceita adesao_aberta';
  END IF;
END $$;
