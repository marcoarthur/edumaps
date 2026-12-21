-- Deploy edumaps:canal_envios_telegram to pg
-- requires: rede_pedidos
--
-- #1032 (rodada OP, OP-06), fase 1: o envio para as listas da escola pelo
-- Telegram, pelo bot público da instalação (o da confirmação do telefone).
-- Só recebe quem confirmou o telefone pelo Telegram (tem o chat_id).
--
--   canal_envios.canal              aceita 'telegram';
--   canal_optouts.canal             aceita 'telegram' (a saída é por canal);
--   canal_envio_destinatarios       ganha telegram_chat_id, em claro só
--                                   enquanto o envio não termina (como o
--                                   e-mail); email_hash passa a ser o hash
--                                   do endereço do canal ('tg:<chat_id>').

BEGIN;

  ALTER TABLE clean.canal_envios DROP CONSTRAINT canal_envios_canal_check;
  ALTER TABLE clean.canal_envios ADD CONSTRAINT canal_envios_canal_check
    CHECK (canal IN ('email', 'telegram'));
  COMMENT ON COLUMN clean.canal_envios.canal IS
    'Canal do envio: email ou telegram (#1032, bot público da instalação; só quem confirmou o telefone pelo Telegram).';

  ALTER TABLE clean.canal_optouts DROP CONSTRAINT canal_optouts_canal_check;
  ALTER TABLE clean.canal_optouts ADD CONSTRAINT canal_optouts_canal_check
    CHECK (canal IN ('email', 'telegram'));
  COMMENT ON COLUMN clean.canal_optouts.email_hash IS
    'SHA-256 (hex) do endereço do canal: o e-mail normalizado, ou ''tg:<chat_id>'' no Telegram.';

  ALTER TABLE clean.canal_envio_destinatarios ADD COLUMN telegram_chat_id bigint;
  COMMENT ON COLUMN clean.canal_envio_destinatarios.telegram_chat_id IS
    'Chat do Telegram do destinatário (envio pelo Telegram), em claro SÓ enquanto o envio não terminou; NULL ao concluir/cancelar ou na exclusão do contato. PII.';
  COMMENT ON COLUMN clean.canal_envio_destinatarios.email_hash IS
    'SHA-256 (hex) do endereço do canal: o e-mail normalizado, ou ''tg:<chat_id>'' no Telegram. Base do dedupe e do opt-out.';

COMMIT;
