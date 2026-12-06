-- Verify edumaps:censo_matriculas_serie on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.censo_matriculas_serie') IS NULL THEN
    RAISE EXCEPTION 'clean.censo_matriculas_serie ausente';
  END IF;
  -- a edição corrente está na série (mesmas escolas que clean.censo_matriculas)
  IF (SELECT count(*) FROM clean.censo_matriculas m
       WHERE NOT EXISTS (SELECT 1 FROM clean.censo_matriculas_serie s
                          WHERE s.nu_ano_censo = m.nu_ano_censo AND s.co_entidade = m.co_entidade)) > 0 THEN
    RAISE EXCEPTION 'clean.censo_matriculas_serie sem a edição corrente';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.censo_matriculas_serie', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em clean.censo_matriculas_serie';
  END IF;
END $$;

ROLLBACK;
