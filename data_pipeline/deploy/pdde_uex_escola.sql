-- Deploy edumaps:pdde_uex_escola to pg
-- requires: pdde_uex
--
-- #714 (épico #712, o dinheiro da escola): a ligação da UEx (associação que
-- recebe o PDDE) à escola. A CGU não traz o INEP: a ligação automática é pelo
-- nome, no município, com a confiança; o gestor confirma ou corrige no painel
-- e a palavra dele vale. O repasse por escola e por mês fica materializado.

BEGIN;

-- A ligação automática (pública), recalculada pelo job ligar_uex_escola.
CREATE TABLE clean.uex_escola_sugestao (
  cnpj_uex      TEXT        PRIMARY KEY,
  nome_uex      TEXT,
  codigo_ibge   TEXT        NOT NULL,
  codigo_inep   BIGINT,
  pontuacao     NUMERIC     NOT NULL,
  margem        NUMERIC     NOT NULL,
  confianca     TEXT        NOT NULL,
  segundo_inep  BIGINT,
  versao        TEXT        NOT NULL,
  calculado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT uex_escola_sugestao_confianca_ck CHECK (confianca IN ('alta', 'media', 'baixa', 'sem_candidato')),
  CONSTRAINT uex_escola_sugestao_candidato_ck CHECK ((codigo_inep IS NULL) = (confianca = 'sem_candidato'))
);
CREATE INDEX ix_uex_escola_sugestao_inep ON clean.uex_escola_sugestao (codigo_inep);
CREATE INDEX ix_uex_escola_sugestao_ibge ON clean.uex_escola_sugestao (codigo_ibge);
COMMENT ON TABLE clean.uex_escola_sugestao IS
'#714: a escola mais parecida com cada UEx pelo nome, no município (pontuação 0 a 1, margem para o segundo candidato, confiança). Entram no repasse por escola só alta e média, e só sem confirmação do gestor.';

GRANT SELECT ON clean.uex_escola_sugestao TO edumaps_leitor;

-- A palavra do gestor (interna: sem GRANT ao leitor). cnpj_uex nulo = a
-- escola não tem UEx.
CREATE TABLE clean.uex_escola_confirmacao (
  codigo_inep    BIGINT      PRIMARY KEY,
  cnpj_uex       TEXT,
  gestor_id      BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  confirmado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT uex_escola_confirmacao_cnpj_ck CHECK (cnpj_uex IS NULL OR cnpj_uex ~ '^[0-9]{14}$')
);
CREATE INDEX ix_uex_escola_confirmacao_cnpj ON clean.uex_escola_confirmacao (cnpj_uex);
COMMENT ON TABLE clean.uex_escola_confirmacao IS
'#714: a UEx da escola confirmada pelo gestor (vale sobre a ligação automática). cnpj_uex nulo = a escola não tem UEx.';

CREATE TABLE clean.uex_escola_auditoria (
  id             BIGSERIAL   PRIMARY KEY,
  codigo_inep    BIGINT      NOT NULL,
  gestor_id      BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  acao           TEXT        NOT NULL CHECK (acao IN ('confirmou', 'escolheu_outra', 'sem_uex')),
  cnpj_anterior  TEXT,
  cnpj_novo      TEXT,
  criado_em      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX ix_uex_escola_auditoria_inep ON clean.uex_escola_auditoria (codigo_inep, criado_em DESC);
COMMENT ON TABLE clean.uex_escola_auditoria IS
'#714: quem confirmou ou corrigiu a UEx da escola, quando, de qual para qual.';

-- O repasse do PDDE por escola e por mês (refeito por município).
CREATE TABLE analytics.pdde_escola_mes (
  codigo_inep  BIGINT  NOT NULL,
  ano_mes      TEXT    NOT NULL,
  cnpj_uex     TEXT    NOT NULL,
  valor        NUMERIC NOT NULL,
  origem       TEXT    NOT NULL CHECK (origem IN ('gestor', 'automatica')),
  confianca    TEXT    NOT NULL CHECK (confianca IN ('confirmada', 'alta', 'media')),
  versao       TEXT    NOT NULL,
  codigo_ibge  TEXT    NOT NULL,
  PRIMARY KEY (codigo_inep, ano_mes, cnpj_uex)
);
CREATE INDEX ix_pdde_escola_mes_ibge ON analytics.pdde_escola_mes (codigo_ibge);
COMMENT ON TABLE analytics.pdde_escola_mes IS
'#714: o PDDE por escola e por mês: a UEx confirmada pelo gestor ou, sem confirmação, a ligada automaticamente com confiança alta ou média. Estornos já somados.';

COMMIT;
