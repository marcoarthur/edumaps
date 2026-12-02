-- Verify edumaps:pdde_fnde on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.pdde_fnde_repasse') IS NULL OR to_regclass('clean.pdde_fnde_prestacao') IS NULL THEN
    RAISE EXCEPTION 'tabelas do PDDE Info ausentes';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'analytics.pdde_escola_mes'::regclass AND attname = 'fracao' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'analytics.pdde_escola_mes.fracao ausente';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid IN ('clean.pdde_fnde_repasse'::regclass, 'clean.pdde_fnde_prestacao'::regclass)
             AND attname IN ('telefone', 'conta', 'agencia', 'saldo') AND NOT attisdropped) THEN
    RAISE EXCEPTION 'dado que não se guarda (telefone/conta/saldo) nas tabelas do PDDE Info';
  END IF;
END $$;

ROLLBACK;
