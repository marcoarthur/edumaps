-- Revert edumaps:rede_whatsapp from pg

BEGIN;

  DELETE FROM clean.canal_optouts WHERE canal = 'whatsapp';
  DELETE FROM clean.canal_envios WHERE canal = 'whatsapp';
  DROP INDEX clean.canal_envio_dest_wa_mensagem_idx;
  ALTER TABLE clean.canal_envio_destinatarios
    DROP COLUMN telefone, DROP COLUMN wa_mensagem_id, DROP COLUMN wa_situacao,
    DROP COLUMN wa_cobrada, DROP COLUMN wa_categoria, DROP COLUMN wa_atualizado_em;
  ALTER TABLE clean.canal_optouts DROP CONSTRAINT canal_optouts_canal_check;
  ALTER TABLE clean.canal_optouts ADD CONSTRAINT canal_optouts_canal_check CHECK (canal IN ('email', 'telegram'));
  ALTER TABLE clean.canal_envios DROP CONSTRAINT canal_envios_whatsapp_modelo;
  ALTER TABLE clean.canal_envios DROP COLUMN modelo_tipo, DROP COLUMN modelo_campos;
  ALTER TABLE clean.canal_envios DROP CONSTRAINT canal_envios_canal_check;
  ALTER TABLE clean.canal_envios ADD CONSTRAINT canal_envios_canal_check CHECK (canal IN ('email', 'telegram'));
  DROP TABLE clean.rede_whatsapp_modelos;
  DROP TABLE clean.rede_whatsapp_contas;

COMMIT;
