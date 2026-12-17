-- Deploy edumaps:mural_rede to pg
-- requires: mural_pdde
-- requires: rede_acesso
--
-- #961 (épico #962, MP-05): a secretaria e o Mural das suas escolas.
--   * a suspensão: de uma escola (cod_inep) ou da rede inteira (cod_inep
--     NULL). Tira tudo do ar e não apaga nada; retomar devolve o que estava
--     publicado. A linha fica como registro (quem, quando, o motivo);
--   * o modo período eleitoral: a rede liga, com as datas, e o Mural das suas
--     escolas sai do ar no período, inclusive o que já estava publicado (Lei
--     9.504/1997, art. 73, VI, "b"). O produto lembra; não liga sozinho.
-- A rede é a chave de rede_vinculos (tp_dependencia, co_municipio). Internas
-- (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_suspensoes (
  id              bigserial   PRIMARY KEY,
  tp_dependencia  smallint    NOT NULL CHECK (tp_dependencia IN (2, 3)),
  co_municipio    integer     NOT NULL CHECK (co_municipio BETWEEN 1000000 AND 9999999),
  cod_inep        bigint,
  motivo          text        NOT NULL CHECK (length(btrim(motivo)) BETWEEN 10 AND 500),
  suspensa_em     timestamptz NOT NULL DEFAULT now(),
  suspensa_por    bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  retomada_em     timestamptz,
  retomada_por    bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL
);

CREATE UNIQUE INDEX mural_suspensoes_ativa_un
  ON clean.mural_suspensoes (tp_dependencia, co_municipio, coalesce(cod_inep, 0))
  WHERE retomada_em IS NULL;

COMMENT ON TABLE clean.mural_suspensoes IS
'#961 (MP-05): a suspensão do Mural Público pela rede, de uma escola (cod_inep) ou da rede inteira (cod_inep NULL). Ativa enquanto retomada_em é NULL. Não apaga nada.';

CREATE TABLE clean.mural_periodos_eleitorais (
  id              bigserial   PRIMARY KEY,
  tp_dependencia  smallint    NOT NULL CHECK (tp_dependencia IN (2, 3)),
  co_municipio    integer     NOT NULL CHECK (co_municipio BETWEEN 1000000 AND 9999999),
  inicio          date        NOT NULL,
  fim             date        NOT NULL,
  definido_em     timestamptz NOT NULL DEFAULT now(),
  definido_por    bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  cancelado_em    timestamptz,
  cancelado_por   bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  CONSTRAINT mural_periodo_ordem_ck CHECK (fim >= inicio AND fim - inicio <= 200)
);

CREATE INDEX mural_periodos_rede_ix
  ON clean.mural_periodos_eleitorais (tp_dependencia, co_municipio, fim) WHERE cancelado_em IS NULL;

COMMENT ON TABLE clean.mural_periodos_eleitorais IS
'#961 (MP-05): o modo período eleitoral que a rede liga. Entre inicio e fim (inclusive), o Mural das escolas da rede sai do ar. Cancelado: cancelado_em.';

COMMIT;
