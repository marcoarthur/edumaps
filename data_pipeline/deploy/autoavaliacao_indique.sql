-- Deploy edumaps:autoavaliacao_indique to pg
-- requires: rede_whatsapp

BEGIN;

-- #1033 (rodada OP, OP-07): a autoavaliação participativa da escola pelos
-- Indicadores da Qualidade na Educação (Indique, Ensino Fundamental, 2013).
-- A escola registra o que o coletivo decidiu (a cor de cada indicador e de
-- cada dimensão, o porquê, a divergência) e as prioridades, que viram
-- objetivos do plano de gestão. O catálogo (dimensões e indicadores) fica no
-- código (EduMaps::Model::Autoavaliacao). Internas: sem GRANT ao
-- edumaps_leitor; a rede vê só o agregado e o que a escola encaminhou.
CREATE TABLE clean.autoavaliacoes (
  id              BIGSERIAL   PRIMARY KEY,
  cod_inep        BIGINT      NOT NULL,
  ano             SMALLINT    NOT NULL CHECK (ano BETWEEN 2000 AND 2100),
  versao          TEXT        NOT NULL DEFAULT 'indique-ef-2013',
  situacao        TEXT        NOT NULL DEFAULT 'rascunho' CHECK (situacao IN ('rascunho', 'concluida')),
  realizada_em    DATE,
  coordenacao     TEXT        CHECK (coordenacao IS NULL OR length(coordenacao) <= 200),
  participantes   JSONB       NOT NULL DEFAULT '{}'::jsonb,
  observacao      TEXT        CHECK (observacao IS NULL OR length(observacao) <= 2000),
  criado_por      BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  criado_em       TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em   TIMESTAMPTZ NOT NULL DEFAULT now(),
  concluida_em    TIMESTAMPTZ,
  concluida_por   BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  reaberta_em     TIMESTAMPTZ,
  UNIQUE (cod_inep, ano),
  CONSTRAINT autoavaliacoes_conclusao_ck CHECK ((situacao = 'concluida') = (concluida_em IS NOT NULL))
);
COMMENT ON TABLE clean.autoavaliacoes IS
'#1033: a autoavaliação da escola pelo Indique, uma por ano: a data, quem coordenou, quantos participaram por segmento (só números) e a situação. Interna (sem GRANT ao leitor).';

-- indicador = 0 é a cor da dimensão (decidida pelo grupo, não uma média)
CREATE TABLE clean.autoavaliacao_cores (
  autoavaliacao_id BIGINT     NOT NULL REFERENCES clean.autoavaliacoes (id) ON DELETE CASCADE,
  dimensao        SMALLINT    NOT NULL CHECK (dimensao BETWEEN 1 AND 7),
  indicador       SMALLINT    NOT NULL CHECK (indicador BETWEEN 0 AND 9),
  cor             TEXT        CHECK (cor IS NULL OR cor IN ('verde', 'amarelo', 'vermelho')),
  divergencia     BOOLEAN     NOT NULL DEFAULT false,
  justificativa   TEXT        CHECK (justificativa IS NULL OR length(justificativa) <= 2000),
  encaminhar      BOOLEAN     NOT NULL DEFAULT false,
  problema        TEXT        CHECK (problema IS NULL OR length(problema) <= 1000),
  PRIMARY KEY (autoavaliacao_id, dimensao, indicador),
  CONSTRAINT autoavaliacao_cores_encaminhar_ck CHECK (NOT encaminhar OR length(btrim(coalesce(problema, ''))) >= 3)
);
COMMENT ON TABLE clean.autoavaliacao_cores IS
'#1033: a cor que o coletivo deu a cada indicador (indicador 0 = a dimensão), o porquê, a divergência e o problema que a escola encaminha à secretaria. Interna (sem GRANT ao leitor).';

CREATE TABLE clean.autoavaliacao_prioridades (
  id               BIGSERIAL  PRIMARY KEY,
  autoavaliacao_id BIGINT     NOT NULL REFERENCES clean.autoavaliacoes (id) ON DELETE CASCADE,
  dimensao         SMALLINT   NOT NULL CHECK (dimensao BETWEEN 1 AND 7),
  indicador        SMALLINT   CHECK (indicador IS NULL OR indicador BETWEEN 1 AND 9),
  problema         TEXT       NOT NULL CHECK (length(btrim(problema)) BETWEEN 3 AND 300),
  ordem            INTEGER    NOT NULL DEFAULT 0,
  objetivo_id      BIGINT     REFERENCES clean.planos_objetivos (id) ON DELETE SET NULL,
  levada_em        TIMESTAMPTZ
);
CREATE INDEX autoavaliacao_prioridades_aval_idx ON clean.autoavaliacao_prioridades (autoavaliacao_id, ordem);
COMMENT ON TABLE clean.autoavaliacao_prioridades IS
'#1033: as prioridades que a plenária definiu e o objetivo do plano de gestão para o qual cada uma foi levada. Interna (sem GRANT ao leitor).';

COMMIT;
