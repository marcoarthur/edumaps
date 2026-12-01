-- Deploy edumaps:analytics_contexto_ideb_redes to pg
-- requires: analytics_escola_territorio
--
-- #695 (épico #689): a rede entre as redes. A síntese do contexto do IDEB
-- (#691, EduMaps::Model::ContextoIdeb) de cada rede municipal, por etapa e
-- fator, pré-calculada para a comparação entre as redes da UF (a faixa de
-- pontos). Preenchida pela task Minion `refresh_contexto_ideb_redes` (fila
-- analytics), uma UF por job. Redes abaixo do mínimo de escolas não entram.

BEGIN;

CREATE TABLE analytics.contexto_ideb_redes (
  codigo_ibge   TEXT        NOT NULL,
  uf            TEXT        NOT NULL,
  porte         TEXT,
  municipio     TEXT,
  etapa         TEXT        NOT NULL,
  fator         TEXT        NOT NULL,
  n             INTEGER     NOT NULL,
  rho           NUMERIC,
  pearson       NUMERIC,
  ic_inf        NUMERIC,
  ic_sup        NUMERIC,
  tipo          TEXT        NOT NULL,
  esperado      SMALLINT,
  edicao_ideb   INTEGER,
  versao        TEXT        NOT NULL,
  computado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_contexto_ideb_redes PRIMARY KEY (codigo_ibge, etapa, fator, versao),
  CONSTRAINT contexto_ideb_redes_etapa_ck CHECK (etapa IN ('anos_iniciais', 'anos_finais'))
);

CREATE INDEX ix_contexto_ideb_redes_uf ON analytics.contexto_ideb_redes (uf, etapa, fator, versao);

COMMENT ON TABLE analytics.contexto_ideb_redes IS
'#695 (épico #689): a síntese do contexto do IDEB de cada rede municipal (ρ de Spearman, Pearson, intervalo de 95%, tipo) por etapa e fator, para comparar a rede com as outras da UF. Preenchida pela task refresh_contexto_ideb_redes; só redes com o mínimo de escolas.';
COMMENT ON COLUMN analytics.contexto_ideb_redes.tipo IS 'positiva | negativa | nula (o intervalo cruza o zero) | sem_dado | sem_variacao.';
COMMENT ON COLUMN analytics.contexto_ideb_redes.esperado IS 'Direção esperada pela literatura (+1 sobe com o IDEB, −1 desce).';
COMMENT ON COLUMN analytics.contexto_ideb_redes.porte IS 'Classe de população do município (EduMaps::Porte).';

COMMIT;
