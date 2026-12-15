-- Deploy edumaps:rede_contas_escolas to pg
-- requires: rede_politicas_adesao
-- requires: rede_acesso
-- requires: assessor_apontes
--
-- #897 (PL-01): a conta de gestor de uma escola cuja rede tem conta de rede
-- passa a ser CONFERIDA pela rede. A secretaria confirma ou recusa a conta
-- (ou convida a diretora por um link de uso único, em clean.rede_convites);
-- até a confirmação, a conta não vê a faixa do IDEB esperado nem os apontes
-- do assessor. Sem linha em clean.gestor_confirmacoes: a confirmar.
--
-- #898 (PL-02): o último acesso de cada conta (clean.gestores.ultimo_acesso_em),
-- para a rede saber quais escolas já entraram.
--
-- #899 (PL-03): quando o assessor leu cada escola pela última vez
-- (clean.assessor_leituras), para a visão da rede ler os apontes gravados em
-- vez de recalcular todas as escolas a cada abertura.
--
-- Tudo interno (dados de acesso): sem GRANT ao edumaps_leitor; nomes na lista
-- de sensíveis do backend/t/02-models/leitor_grants.t.

BEGIN;

  CREATE TABLE clean.gestor_confirmacoes (
    gestor_id    bigint      PRIMARY KEY REFERENCES clean.gestores (id) ON DELETE CASCADE,
    situacao     text        NOT NULL CHECK (situacao IN ('confirmada', 'recusada')),
    decidido_por bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
    decidido_em  timestamptz NOT NULL DEFAULT NOW()
  );
  COMMENT ON TABLE clean.gestor_confirmacoes IS
    'Conta de gestor conferida pela rede (#897): confirmada ou recusada pela conta de rede da escola. Sem linha: a confirmar.';

  ALTER TABLE clean.gestores ADD COLUMN ultimo_acesso_em timestamptz;
  COMMENT ON COLUMN clean.gestores.ultimo_acesso_em IS
    'Último acesso da conta (#898): o login e, no máximo a cada 10 minutos, o uso da sessão.';

  ALTER TABLE clean.rede_auditoria DROP CONSTRAINT rede_auditoria_acao_check;
  ALTER TABLE clean.rede_auditoria ADD CONSTRAINT rede_auditoria_acao_check
    CHECK (acao IN ('conta_criada', 'convite_gerado', 'convite_aceito', 'vinculo_concedido', 'vinculo_revogado',
                    'escola_conta_criada', 'escola_conta_confirmada', 'escola_conta_recusada'));

  CREATE TABLE clean.assessor_leituras (
    cod_inep bigint      PRIMARY KEY,
    versao   text        NOT NULL,
    lido_em  timestamptz NOT NULL DEFAULT NOW()
  );
  COMMENT ON TABLE clean.assessor_leituras IS
    'Quando o assessor leu cada escola pela última vez (#899), com a versão das regras.';

COMMIT;
