-- Verify edumaps:censo_matriculas_serie_rede on pg

BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.censo_matriculas_serie'::regclass
                  AND attname = 'tp_dependencia' AND NOT attisdropped)
     OR NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.censo_matriculas_serie'::regclass
                  AND attname = 'co_municipio' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'clean.censo_matriculas_serie sem tp_dependencia/co_municipio';
  END IF;
  -- a edição corrente tem a rede de toda escola que está em clean.censo_escolas
  IF EXISTS (SELECT 1 FROM clean.censo_matriculas_serie s
               JOIN clean.censo_escolas c ON c.co_entidade = s.co_entidade AND c.nu_ano_censo = s.nu_ano_censo
              WHERE s.tp_dependencia IS NULL) THEN
    RAISE EXCEPTION 'clean.censo_matriculas_serie sem a rede da edição corrente';
  END IF;
END $$;

ROLLBACK;
