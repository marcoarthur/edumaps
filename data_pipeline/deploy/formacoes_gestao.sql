-- Deploy edumaps:formacoes_gestao to pg
-- requires: mural_retirada_revisada
--
-- #993 (rodada PD, PD-06): a trilha curta de formação em gestão escolar. Um
-- catálogo pequeno e curado: cada item aponta a oferta oficial (o EduMaps
-- não hospeda curso), com a carga horária declarada, a modalidade, se é
-- gratuito, a fonte e a data da última conferência. A abrangência:
--   * nacional: sg_uf, tp_dependencia e co_municipio nulos (a administração);
--   * UF: sg_uf (a administração);
--   * a rede: tp_dependencia e co_municipio (a conta de rede; só as escolas
--     dela veem).
-- Nasce vazia: as ofertas entram pela tela, conferidas na fonte.

BEGIN;

CREATE TABLE clean.formacoes_gestao (
  id              BIGSERIAL   PRIMARY KEY,
  nome            TEXT        NOT NULL CHECK (length(btrim(nome)) BETWEEN 3 AND 150),
  ofertante       TEXT        NOT NULL CHECK (length(btrim(ofertante)) BETWEEN 2 AND 150),
  url             TEXT        NOT NULL CHECK (url ~ '^https://\S+$' AND length(url) <= 500),
  carga_horaria   INTEGER     NOT NULL CHECK (carga_horaria BETWEEN 1 AND 2000),
  modalidade      TEXT        NOT NULL CHECK (modalidade IN ('online', 'presencial', 'hibrida')),
  gratuito        BOOLEAN     NOT NULL,
  sg_uf           CHAR(2)     CHECK (sg_uf IS NULL OR sg_uf ~ '^[A-Z]{2}$'),
  tp_dependencia  SMALLINT,
  co_municipio    INTEGER,
  fonte           TEXT        NOT NULL CHECK (length(btrim(fonte)) BETWEEN 3 AND 300),
  conferido_em    DATE        NOT NULL,
  observacao      TEXT        CHECK (observacao IS NULL OR length(btrim(observacao)) BETWEEN 1 AND 300),
  definido_por    BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  definido_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT formacoes_gestao_rede_ck CHECK ((tp_dependencia IS NULL) = (co_municipio IS NULL)),
  CONSTRAINT formacoes_gestao_escopo_ck CHECK (sg_uf IS NULL OR tp_dependencia IS NULL)
);
CREATE INDEX formacoes_gestao_rede_idx ON clean.formacoes_gestao (tp_dependencia, co_municipio);
COMMENT ON TABLE clean.formacoes_gestao IS
'#993: a trilha curta de formação em gestão escolar: as ofertas oficiais (nacional, UF ou a rede), com a carga declarada, a fonte e a data da conferência. Interna (sem GRANT ao leitor): a da rede é só das escolas dela.';

COMMIT;
