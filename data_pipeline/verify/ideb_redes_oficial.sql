-- Verify edumaps:ideb_redes_oficial on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.ideb_redes') IS NULL THEN
    RAISE EXCEPTION 'clean.ideb_redes ausente';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.ideb_redes'::regclass AND attname = 'ideb_observado' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'clean.ideb_redes sem ideb_observado';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.ideb_redes', 'SELECT') THEN
    RAISE EXCEPTION 'clean.ideb_redes sem SELECT para edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
