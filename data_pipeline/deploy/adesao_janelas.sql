-- Deploy edumaps:adesao_janelas to pg
-- requires: assessor_inclusao_sem_recurso
--
-- #869 (épico #854): as janelas de adesão aos programas do PDDE. Não há
-- fonte oficial estruturada (os avisos saem em notícias do MEC e do FNDE):
-- a janela é INFORMADA, pela rede (para as suas escolas) ou pelo admin
-- (nacional, sem rede). O programa é o id do arquivo curado de
-- elegibilidade (backend/share/elegibilidade.yml), conferido na aplicação.
-- E o sinal adesao_aberta do assessor (assessor-v7).

BEGIN;

CREATE TABLE clean.adesao_janelas (
  id              BIGSERIAL   PRIMARY KEY,
  programa        TEXT        NOT NULL CHECK (programa ~ '^[a-z0-9-]{1,60}$'),
  inicio          DATE        NOT NULL,
  fim             DATE        NOT NULL,
  aviso_url       TEXT        NOT NULL CHECK (aviso_url ~ '^https://\S+$' AND length(aviso_url) <= 500),
  observacao      TEXT        CHECK (observacao IS NULL OR length(btrim(observacao)) BETWEEN 1 AND 300),
  tp_dependencia  SMALLINT,
  co_municipio    INTEGER,
  definido_por    BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  definido_em     TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT adesao_janelas_ordem_ck CHECK (fim >= inicio),
  CONSTRAINT adesao_janelas_rede_ck CHECK ((tp_dependencia IS NULL) = (co_municipio IS NULL))
);
CREATE INDEX adesao_janelas_fim_idx ON clean.adesao_janelas (fim);
COMMENT ON TABLE clean.adesao_janelas IS
'#869: as janelas de adesão aos programas do PDDE, informadas pela rede (tp_dependencia, co_municipio) ou pelo admin (nacional: os dois nulos), com o link do aviso oficial. Interna (sem GRANT ao leitor).';

ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte', 'prestacao_chegando',
                   'pendencia_fnde', 'natureza_excede', 'programa_elegivel', 'inclusao_sem_recurso', 'adesao_aberta'));

COMMIT;
