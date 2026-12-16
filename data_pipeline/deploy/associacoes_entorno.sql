-- Deploy edumaps:associacoes_entorno to pg
-- #932 (rodada OS): as associações e fundações privadas ativas de cultura e
-- arte, esporte e educação, do CNPJ aberto da Receita Federal, localizadas
-- pelo CNEFE 2022 (IBGE). Só o institucional: sem telefone, e-mail, sócios,
-- logradouro nem número (o endereço serve só para localizar). Sem GRANT ao
-- edumaps_leitor (OS-06).
BEGIN;

-- O município da Receita é o código TOM/SIAFI, não o do IBGE.
CREATE TABLE clean.receita_municipio (
  codigo_receita text PRIMARY KEY,
  nome           text NOT NULL,
  sigla_uf       text,
  codigo_ibge    text,
  origem         text NOT NULL CHECK (origem IN ('siafi', 'nome', 'nao_resolvido')),
  CHECK ((codigo_ibge IS NULL) = (origem = 'nao_resolvido'))
);
COMMENT ON TABLE clean.receita_municipio IS
  '#932: o código de município da Receita (TOM/SIAFI) e o do IBGE, pelo de-para SIAFI das UEx do PDDE ou pelo nome na UF.';

CREATE TABLE clean.associacoes (
  cnpj              text PRIMARY KEY CHECK (cnpj ~ '^\d{14}$'),
  razao_social      text NOT NULL,
  nome_fantasia     text,
  natureza_juridica text NOT NULL,
  cnae_principal    text NOT NULL,
  cnaes             text[] NOT NULL,
  areas             text[] NOT NULL CHECK (cardinality(areas) > 0),
  data_inicio       date,
  bairro            text,
  cep               text,
  sigla_uf          text,
  codigo_ibge       text,
  geom              geometry(Point, 4674),
  localizacao       text CHECK (localizacao IN ('endereco', 'cep')),
  nv_geo_coord      smallint,
  edicao            text NOT NULL,
  versao            text NOT NULL,
  carregado_em      timestamptz NOT NULL DEFAULT now(),
  CHECK ((geom IS NULL) = (localizacao IS NULL))
);
CREATE INDEX ix_associacoes_geom ON clean.associacoes USING gist (geom);
CREATE INDEX ix_associacoes_municipio ON clean.associacoes (codigo_ibge);
COMMENT ON TABLE clean.associacoes IS
  '#932: associações (399-9) e fundações privadas (306-9) ativas com CNAE de cultura e arte, esporte ou educação (lista curada associacoes-vN), sem as UEx do PDDE. Localização: o ponto do endereço no CNEFE 2022 (CEP e número) ou o centro do CEP calculado do CNEFE; sem casamento, NULL.';

COMMIT;
