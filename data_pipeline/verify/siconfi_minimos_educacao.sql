-- Verify edumaps:siconfi_minimos_educacao on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.siconfi_minimos_educacao') IS NULL THEN
    RAISE EXCEPTION 'tabela clean.siconfi_minimos_educacao ausente';
  END IF;
END $$;

ROLLBACK;
