-- Deploy edumaps:pdde_prestacao_contas to pg
-- requires: pdde_fnde
-- requires: planos_custo_executado
-- requires: rede_acesso
--
-- #717 (épico #712): a prestação de contas assistida do PDDE.
--   * os prazos que a REDE (EEx) define para as suas UEx: o FNDE delegou à
--     EEx o prazo da prestação de contas da UEx (Comunicado 72/2021);
--   * o texto da pendência atual e o dos dados cadastrais do relatório por
--     escola do PDDE Info (públicos);
--   * a relação de pagamentos na execução da ação do plano: documento fiscal,
--     CNPJ e nome do fornecedor (só pessoa jurídica: o CHECK recusa CPF) e a
--     natureza da despesa.

BEGIN;

CREATE TABLE clean.rede_pdde_prazos (
  tp_dependencia     SMALLINT    NOT NULL,
  co_municipio       INTEGER     NOT NULL,
  ano                INTEGER     NOT NULL,
  prazo_execucao     DATE,
  prazo_prestacao    DATE,
  definido_por       BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  definido_em        TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (tp_dependencia, co_municipio, ano),
  CONSTRAINT rede_pdde_prazos_ordem_ck CHECK (prazo_execucao IS NULL OR prazo_prestacao IS NULL OR prazo_prestacao >= prazo_execucao)
);
COMMENT ON TABLE clean.rede_pdde_prazos IS
'#717: os prazos do PDDE que a rede (EEx) define para as UEx das suas escolas, por ano: a execução e a prestação de contas da UEx à EEx. Interna (sem GRANT ao leitor).';

ALTER TABLE clean.pdde_fnde_repasse
  ADD COLUMN pc_texto TEXT,
  ADD COLUMN cadastro_texto TEXT;
COMMENT ON COLUMN clean.pdde_fnde_repasse.pc_texto IS
'#717: o texto "Prestação de Contas" do relatório por escola do PDDE Info (a pendência atual da UEx e da EEx, no dia da carga).';
COMMENT ON COLUMN clean.pdde_fnde_repasse.cadastro_texto IS
'#717: o texto "Dados Cadastrais - PDDEWeb" do relatório por escola (o mandato do dirigente da UEx).';

ALTER TABLE clean.planos_acoes
  ADD COLUMN documento_fiscal TEXT CHECK (documento_fiscal IS NULL OR length(btrim(documento_fiscal)) BETWEEN 1 AND 60),
  ADD COLUMN fornecedor_cnpj  TEXT CHECK (fornecedor_cnpj IS NULL OR fornecedor_cnpj ~ '^[0-9]{14}$'),
  ADD COLUMN fornecedor_nome  TEXT CHECK (fornecedor_nome IS NULL OR length(btrim(fornecedor_nome)) BETWEEN 1 AND 200),
  ADD COLUMN natureza         TEXT CHECK (natureza IS NULL OR natureza IN ('custeio', 'capital'));
COMMENT ON COLUMN clean.planos_acoes.fornecedor_cnpj IS
'#717: o CNPJ do fornecedor (14 dígitos). CPF não é aceito: a relação de pagamentos não guarda pessoa física.';

COMMIT;
