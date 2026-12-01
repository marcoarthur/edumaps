-- Deploy edumaps:pdde_uex to pg
-- requires: transferencia_educ
--
-- #713 (épico #712, o dinheiro da escola): o PDDE (ação 0515) às UEx
-- (associações das escolas), uma linha por repasse, da carga mensal da CGU
-- (Portal da Transparência). A clean.transferencia_educ continua com o
-- agregado municipal. Dado público (repasse a pessoa jurídica).
-- Município pelo código SIAFI (de-para derivado dos arquivos) ou pelo CNPJ
-- da própria UEx; não resolvido = codigo_ibge nulo (nunca um vizinho).

BEGIN;

CREATE TABLE clean.pdde_uex (
  id                BIGSERIAL PRIMARY KEY,
  cnpj_uex          TEXT        NOT NULL,
  nome_uex          TEXT,
  codigo_ibge       TEXT,
  uf                TEXT,
  codigo_siafi      TEXT,
  acao              TEXT        NOT NULL,
  nome_acao         TEXT,
  ano_mes           TEXT        NOT NULL,
  valor             NUMERIC     NOT NULL,
  origem_municipio  TEXT        NOT NULL,
  carregado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pdde_uex_ano_mes_ck CHECK (ano_mes ~ '^[0-9]{6}$'),
  CONSTRAINT pdde_uex_origem_ck CHECK (origem_municipio IN ('siafi', 'cnpj', 'nao_resolvido')),
  CONSTRAINT pdde_uex_municipio_ck CHECK ((codigo_ibge IS NULL) = (origem_municipio = 'nao_resolvido'))
);

CREATE INDEX ix_pdde_uex_municipio ON clean.pdde_uex (codigo_ibge, ano_mes);
CREATE INDEX ix_pdde_uex_cnpj ON clean.pdde_uex (cnpj_uex);
CREATE INDEX ix_pdde_uex_ano_mes ON clean.pdde_uex (ano_mes);

COMMENT ON TABLE clean.pdde_uex IS
'#713: PDDE (ação 0515) às UEx (associações de escola), uma linha por repasse (CGU, ZIP mensal de transferências). Estornos negativos. codigo_ibge nulo = município não resolvido (origem_municipio = nao_resolvido). A ligação com a escola é a #714.';
COMMENT ON COLUMN clean.pdde_uex.cnpj_uex IS 'CNPJ da UEx (CÓDIGO FAVORECIDO).';
COMMENT ON COLUMN clean.pdde_uex.origem_municipio IS 'siafi (de-para derivado das linhas de prefeitura) | cnpj (CNPJ da UEx, clean.cnpj_municipio) | nao_resolvido.';
COMMENT ON COLUMN clean.pdde_uex.ano_mes IS 'Mês do repasse (AAAAMM), como no arquivo da CGU.';

GRANT SELECT ON clean.pdde_uex TO edumaps_leitor;

COMMIT;
