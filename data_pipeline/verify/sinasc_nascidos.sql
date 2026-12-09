-- Verify edumaps:sinasc_nascidos on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.sinasc_nascidos') IS NULL THEN
    RAISE EXCEPTION 'clean.sinasc_nascidos ausente';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.sinasc_nascidos', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em clean.sinasc_nascidos';
  END IF;
END $$;

ROLLBACK;
