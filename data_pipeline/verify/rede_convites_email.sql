-- Verify edumaps:rede_convites_email on pg

BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.rede_convites'::regclass AND attname = 'email_enviado_em' AND NOT attisdropped)
     OR NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.rede_convites'::regclass AND attname = 'email_erro' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'colunas do e-mail do convite ausentes';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.rede_convites', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor não pode ler os convites';
  END IF;
END $$;

ROLLBACK;
