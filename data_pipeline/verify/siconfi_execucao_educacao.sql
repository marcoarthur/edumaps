-- Verify edumaps:siconfi_execucao_educacao on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.siconfi_execucao_educacao') IS NULL THEN
    RAISE EXCEPTION 'tabela clean.siconfi_execucao_educacao ausente';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                 WHERE attrelid = 'clean.siconfi_execucao_educacao'::regclass
                   AND attname = 'pago' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'coluna pago ausente em clean.siconfi_execucao_educacao';
  END IF;
END $$;

ROLLBACK;
