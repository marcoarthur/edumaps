-- Revert edumaps:canal_envios_telegram from pg

BEGIN;

  DELETE FROM clean.canal_optouts WHERE canal = 'telegram';
  DELETE FROM clean.canal_envios WHERE canal = 'telegram';
  ALTER TABLE clean.canal_envio_destinatarios DROP COLUMN telegram_chat_id;

  ALTER TABLE clean.canal_optouts DROP CONSTRAINT canal_optouts_canal_check;
  ALTER TABLE clean.canal_optouts ADD CONSTRAINT canal_optouts_canal_check CHECK (canal IN ('email'));
  ALTER TABLE clean.canal_envios DROP CONSTRAINT canal_envios_canal_check;
  ALTER TABLE clean.canal_envios ADD CONSTRAINT canal_envios_canal_check CHECK (canal IN ('email'));

COMMIT;
