-- Verify edumaps:censo_escolas_serie on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.censo_escolas_serie') IS NULL THEN
    RAISE EXCEPTION 'clean.censo_escolas_serie ausente';
  END IF;
  -- a edição corrente está na série (mesmas escolas que clean.censo_escolas)
  IF EXISTS (SELECT 1 FROM clean.censo_escolas e
              WHERE NOT EXISTS (SELECT 1 FROM clean.censo_escolas_serie s
                                 WHERE s.nu_ano_censo = e.nu_ano_censo AND s.co_entidade = e.co_entidade)) THEN
    RAISE EXCEPTION 'clean.censo_escolas_serie sem a edição corrente';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.censo_escolas_serie', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em clean.censo_escolas_serie';
  END IF;
END $$;

ROLLBACK;
