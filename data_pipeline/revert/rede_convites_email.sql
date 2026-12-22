-- Revert edumaps:rede_convites_email from pg

BEGIN;

ALTER TABLE clean.rede_convites DROP COLUMN IF EXISTS email_enviado_em, DROP COLUMN IF EXISTS email_erro;

COMMIT;
