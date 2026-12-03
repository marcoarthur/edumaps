-- Verify edumaps:cgu_acao_nome on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.cgu_acao_nome') IS NULL THEN
    RAISE EXCEPTION 'tabela clean.cgu_acao_nome ausente';
  END IF;
END $$;

ROLLBACK;
