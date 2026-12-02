-- Deploy edumaps:pdde_fnde to pg
-- requires: pdde_calendario
--
-- #729 (épico #712): o PDDE Info do FNDE. O repasse por escola e destinação
-- (com o INEP e o CNPJ da UEx: a ligação oficial UEx -> escola) e a situação
-- da prestação de contas por escola. Dado público (repasse e situação de
-- pessoa jurídica). NÃO entram: contas bancárias, saldos e telefone.
-- A ligação passa a aceitar a origem 'fnde' e a fração da UEx que representa
-- várias escolas (uex-escola-v2).

BEGIN;

CREATE TABLE clean.pdde_fnde_repasse (
  id                 BIGSERIAL   PRIMARY KEY,
  ano                INTEGER     NOT NULL,
  codigo_inep        BIGINT      NOT NULL,
  nome_escola        TEXT,
  uf                 TEXT,
  municipio          TEXT,
  rede               TEXT,
  cnpj_uex           TEXT,
  nome_uex           TEXT,
  cnpj_eex           TEXT,
  destinacao         TEXT        NOT NULL,
  programa           TEXT,
  devido_custeio     NUMERIC,
  devido_capital     NUMERIC,
  ajuste_custeio     NUMERIC,
  ajuste_capital     NUMERIC,
  final_devido       NUMERIC,
  pago_custeio       NUMERIC,
  pago_capital       NUMERIC,
  pago_total         NUMERIC,
  data_pagamento     DATE,
  carregado_em       TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pdde_fnde_repasse_cnpj_ck CHECK (cnpj_uex IS NULL OR cnpj_uex ~ '^[0-9]{14}$'),
  CONSTRAINT pdde_fnde_repasse_un UNIQUE (ano, codigo_inep, destinacao)
);
CREATE INDEX ix_pdde_fnde_repasse_cnpj ON clean.pdde_fnde_repasse (cnpj_uex, ano);
CREATE INDEX ix_pdde_fnde_repasse_uf ON clean.pdde_fnde_repasse (ano, uf);
COMMENT ON TABLE clean.pdde_fnde_repasse IS
'#729: PDDE Info (FNDE), relatório por escola: devido, ajuste e pago por destinação (Básico, Qualidade, Equidade…), com o INEP e o CNPJ da UEx. Sem contas bancárias, saldos nem telefone.';

CREATE TABLE clean.pdde_fnde_prestacao (
  ano              INTEGER NOT NULL,
  programa         TEXT    NOT NULL,
  codigo_inep      BIGINT  NOT NULL,
  nome_escola      TEXT,
  uf               TEXT,
  municipio        TEXT,
  cnpj_uex         TEXT,
  situacao_uex     TEXT,
  suspensao_uex    BOOLEAN,
  cnpj_eex         TEXT,
  nome_eex         TEXT,
  situacao_eex     TEXT,
  suspensao_eex    BOOLEAN,
  valor_previsto   NUMERIC,
  carregado_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (ano, programa, codigo_inep)
);
CREATE INDEX ix_pdde_fnde_prestacao_cnpj ON clean.pdde_fnde_prestacao (cnpj_uex);
COMMENT ON TABLE clean.pdde_fnde_prestacao IS
'#729: PDDE Info (FNDE), situação da prestação de contas por escola, programa e ano: a UEx e a EEx (adimplente, inadimplente, pendência) e a suspensão do pagamento.';

GRANT SELECT ON clean.pdde_fnde_repasse, clean.pdde_fnde_prestacao TO edumaps_leitor;

-- A ligação v2: a origem 'fnde' e a fração da UEx de várias escolas.
ALTER TABLE analytics.pdde_escola_mes DROP CONSTRAINT pdde_escola_mes_origem_check;
ALTER TABLE analytics.pdde_escola_mes DROP CONSTRAINT pdde_escola_mes_confianca_check;
ALTER TABLE analytics.pdde_escola_mes
  ADD CONSTRAINT pdde_escola_mes_origem_check CHECK (origem IN ('gestor', 'fnde', 'automatica')),
  ADD CONSTRAINT pdde_escola_mes_confianca_check CHECK (confianca IN ('confirmada', 'fnde', 'alta', 'media')),
  ADD COLUMN fracao NUMERIC NOT NULL DEFAULT 1 CHECK (fracao > 0 AND fracao <= 1);
COMMENT ON COLUMN analytics.pdde_escola_mes.fracao IS
'#729: a parte do repasse da UEx que cabe à escola quando a UEx representa várias escolas (proporção do pago do FNDE no ano; sem ele, partes iguais). O valor já vem multiplicado.';

COMMIT;
