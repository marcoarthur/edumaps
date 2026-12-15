-- Revert edumaps:rede_contas_escolas from pg

BEGIN;

  DROP TABLE IF EXISTS clean.assessor_leituras;
  DELETE FROM clean.rede_auditoria
   WHERE acao IN ('escola_conta_criada', 'escola_conta_confirmada', 'escola_conta_recusada');
  ALTER TABLE clean.rede_auditoria DROP CONSTRAINT rede_auditoria_acao_check;
  ALTER TABLE clean.rede_auditoria ADD CONSTRAINT rede_auditoria_acao_check
    CHECK (acao IN ('conta_criada', 'convite_gerado', 'convite_aceito', 'vinculo_concedido', 'vinculo_revogado'));
  ALTER TABLE clean.gestores DROP COLUMN IF EXISTS ultimo_acesso_em;
  DROP TABLE IF EXISTS clean.gestor_confirmacoes;

COMMIT;
