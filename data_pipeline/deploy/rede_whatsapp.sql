-- Deploy edumaps:rede_whatsapp to pg
-- requires: canal_envios_telegram
--
-- #1032 (rodada OP, OP-06), fase 2: o WhatsApp da rede nas listas da escola.
-- A rede paga (decisão do developer, 20/12/2026): a conta da Meta (o número e a
-- cobrança) é da rede, cadastrada pela própria rede (21/12/2026).
--
--   clean.rede_whatsapp_contas    a conta WhatsApp Business da rede: o número,
--                                 o token e o segredo do app CIFRADOS com a
--                                 chave mestra (pgp_sym), o token de
--                                 verificação do webhook (aleatório) e a
--                                 suspensão pelo admin;
--   clean.rede_whatsapp_modelos   os modelos aprovados na Meta pela rede, um
--                                 por tipo (convocação de reunião, aviso de
--                                 pesquisa, lembrete de prazo);
--   canal_envios                  canal 'whatsapp', o tipo do modelo e os
--                                 campos preenchidos pela escola;
--   canal_envio_destinatarios     o telefone (em claro só enquanto o envio
--                                 não termina), o id da mensagem na Meta, a
--                                 situação dela e se foi cobrada (categoria):
--                                 a base do gasto por mês e por escola.
--
-- Dado interno: SEM GRANT ao edumaps_leitor (lista de sensíveis em
-- t/02-models/leitor_grants.t).

BEGIN;

  CREATE TABLE clean.rede_whatsapp_contas (
    tp_dependencia     SMALLINT    NOT NULL,
    co_municipio       INTEGER     NOT NULL,
    waba_id            TEXT        NOT NULL CHECK (waba_id ~ '^\d{5,25}$'),
    phone_number_id    TEXT        NOT NULL CHECK (phone_number_id ~ '^\d{5,25}$'),
    numero_exibicao    TEXT,
    token_cifrado      TEXT        NOT NULL,
    app_secret_cifrado TEXT        NOT NULL,
    verify_token       TEXT        NOT NULL,
    ligado             BOOLEAN     NOT NULL DEFAULT false,
    verificado_em      TIMESTAMPTZ,
    suspenso_em        TIMESTAMPTZ,
    suspenso_motivo    TEXT,
    atualizado_por     BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
    atualizado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (tp_dependencia, co_municipio),
    UNIQUE (verify_token)
  );
  COMMENT ON TABLE clean.rede_whatsapp_contas IS
    '#1032: a conta WhatsApp Business (Cloud API) da rede de ensino, cadastrada pela rede. O token e o segredo do app ficam cifrados (pgp_sym_encrypt, hex) com EDUMAPS_CONFIG_MASTER_KEY e nunca voltam à tela. A rede paga as mensagens à Meta.';
  COMMENT ON COLUMN clean.rede_whatsapp_contas.verify_token IS
    'Identifica a rede na URL do webhook e responde ao desafio de verificação da Meta (hub.verify_token). Aleatório, gerado pelo EduMaps.';
  COMMENT ON COLUMN clean.rede_whatsapp_contas.ligado IS
    'A rede ligou o envio (só depois de testar a conexão). Com suspenso_em, o admin segura o envio da rede.';

  CREATE TABLE clean.rede_whatsapp_modelos (
    tp_dependencia SMALLINT    NOT NULL,
    co_municipio   INTEGER     NOT NULL,
    tipo           TEXT        NOT NULL CHECK (tipo IN ('reuniao', 'pesquisa', 'prazo')),
    nome           TEXT        NOT NULL CHECK (nome ~ '^[a-z0-9_]+$' AND length(nome) <= 512),
    idioma         TEXT        NOT NULL DEFAULT 'pt_BR' CHECK (idioma ~ '^[a-z]{2}(_[A-Z]{2})?$'),
    situacao       TEXT,
    categoria      TEXT,
    parametros     SMALLINT,
    corpo          TEXT,
    verificado_em  TIMESTAMPTZ,
    PRIMARY KEY (tp_dependencia, co_municipio, tipo),
    FOREIGN KEY (tp_dependencia, co_municipio)
      REFERENCES clean.rede_whatsapp_contas (tp_dependencia, co_municipio) ON DELETE CASCADE
  );
  COMMENT ON TABLE clean.rede_whatsapp_modelos IS
    '#1032: os modelos de mensagem aprovados na Meta pela rede, um por tipo. situacao, categoria (UTILITY, MARKETING...), parametros e corpo são lidos da Meta na verificação.';

  ALTER TABLE clean.canal_envios DROP CONSTRAINT canal_envios_canal_check;
  ALTER TABLE clean.canal_envios ADD CONSTRAINT canal_envios_canal_check
    CHECK (canal IN ('email', 'telegram', 'whatsapp'));
  ALTER TABLE clean.canal_envios
    ADD COLUMN modelo_tipo TEXT CHECK (modelo_tipo IN ('reuniao', 'pesquisa', 'prazo')),
    ADD COLUMN modelo_campos JSONB,
    ADD CONSTRAINT canal_envios_whatsapp_modelo CHECK (canal <> 'whatsapp' OR modelo_tipo IS NOT NULL);
  COMMENT ON COLUMN clean.canal_envios.canal IS
    'Canal do envio: email, telegram (#1032, bot público) ou whatsapp (#1032, a conta da rede, por modelo aprovado).';
  COMMENT ON COLUMN clean.canal_envios.modelo_tipo IS
    'WhatsApp: o tipo do modelo da rede (reuniao, pesquisa, prazo).';
  COMMENT ON COLUMN clean.canal_envios.modelo_campos IS
    'WhatsApp: os campos que a escola preencheu, na ordem dos parâmetros do modelo depois do nome da escola (ex.: ["quinta, 19h", "no pátio"]).';

  ALTER TABLE clean.canal_optouts DROP CONSTRAINT canal_optouts_canal_check;
  ALTER TABLE clean.canal_optouts ADD CONSTRAINT canal_optouts_canal_check
    CHECK (canal IN ('email', 'telegram', 'whatsapp'));

  ALTER TABLE clean.canal_envio_destinatarios
    ADD COLUMN telefone TEXT,
    ADD COLUMN wa_mensagem_id TEXT,
    ADD COLUMN wa_situacao TEXT,
    ADD COLUMN wa_cobrada BOOLEAN,
    ADD COLUMN wa_categoria TEXT,
    ADD COLUMN wa_atualizado_em TIMESTAMPTZ;
  CREATE INDEX canal_envio_dest_wa_mensagem_idx
    ON clean.canal_envio_destinatarios (wa_mensagem_id) WHERE wa_mensagem_id IS NOT NULL;
  COMMENT ON COLUMN clean.canal_envio_destinatarios.telefone IS
    'WhatsApp: o telefone (E.164 sem +) do destinatário, em claro SÓ enquanto o envio não terminou; NULL ao concluir/cancelar ou na exclusão do contato. PII.';
  COMMENT ON COLUMN clean.canal_envio_destinatarios.wa_cobrada IS
    'WhatsApp: a Meta informou (webhook de status, pricing.billable) que a mensagem foi cobrada. A base do gasto da rede; wa_categoria é a categoria de preço.';

COMMIT;
