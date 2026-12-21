-- Deploy edumaps:rede_convites_email to pg
-- requires: autoavaliacao_indique
--
-- #1042 (OE-01): o convite das escolas em lote sai por e-mail da plataforma.
-- O convite guarda se o e-mail saiu ou falhou (o motivo curto, sem o
-- endereço nem o token), para a tela da rede dizer por conta.

BEGIN;

ALTER TABLE clean.rede_convites
  ADD COLUMN IF NOT EXISTS email_enviado_em TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS email_erro TEXT CHECK (email_erro IS NULL OR length(email_erro) <= 300);

COMMENT ON COLUMN clean.rede_convites.email_enviado_em IS
  'Quando o e-mail com este convite saiu pela plataforma (#1042); NULL = não saiu por e-mail (link copiado ou falha).';
COMMENT ON COLUMN clean.rede_convites.email_erro IS
  'O motivo curto da falha do e-mail deste convite (#1042), sem endereço nem token.';

COMMIT;
