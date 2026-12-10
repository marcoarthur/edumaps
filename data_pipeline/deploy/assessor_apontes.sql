-- Deploy edumaps:assessor_apontes to pg
-- requires: manutencao_natureza_diretrizes

-- #855 (épico #854, AS-09): os apontes do assessor do gestor, com o rastro.
-- Cada aponte é uma regra do método assessor-vN que disparou para a escola:
-- a frase, os dados que a dispararam (jsonb), o prazo e a versão das regras.
-- Único por escola, sinal e chave (a chave identifica a ocorrência: o ano do
-- repasse, o exercício da prestação…). O aponte que deixa de valer é
-- encerrado, não apagado. O desfecho (dispensar, virar ação) é da #856.
-- Dado da escola: sem GRANT ao edumaps_leitor.

BEGIN;

CREATE TABLE clean.assessor_apontes (
  id             BIGSERIAL   PRIMARY KEY,
  cod_inep       BIGINT      NOT NULL,
  sinal          TEXT        NOT NULL CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte',
                                                       'prestacao_chegando', 'pendencia_fnde')),
  chave          TEXT        NOT NULL CHECK (length(chave) BETWEEN 1 AND 100),
  versao         TEXT        NOT NULL,
  frase          TEXT        NOT NULL CHECK (length(btrim(frase)) BETWEEN 1 AND 600),
  dados          JSONB       NOT NULL DEFAULT '{}'::jsonb,
  prazo          DATE,
  situacao       TEXT        NOT NULL DEFAULT 'aberto' CHECK (situacao IN ('aberto', 'encerrado')),
  criado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  encerrado_em   TIMESTAMPTZ,
  CONSTRAINT assessor_apontes_un UNIQUE (cod_inep, sinal, chave),
  CONSTRAINT assessor_apontes_encerrado_ck CHECK ((situacao = 'encerrado') = (encerrado_em IS NOT NULL))
);
CREATE INDEX ix_assessor_apontes_inep ON clean.assessor_apontes (cod_inep, situacao);
COMMENT ON TABLE clean.assessor_apontes IS
'#855 (épico #854): os apontes do assessor do gestor, regras do método assessor-vN sobre o perfil da escola, com os dados que os dispararam, o prazo e a versão (o rastro, AS-09). Interna (sem GRANT ao leitor).';

COMMIT;
