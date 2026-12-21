-- Deploy edumaps:rede_pedidos to pg
-- requires: censo_escolas_serie

BEGIN;

-- #1031 (rodada OP, OP-05): os pedidos da rede à escola, com prazo, motivo e
-- resposta. A rede pede um documento ou uma confirmação; a escola (só a
-- conta confirmada pela rede, #897) responde com um texto e, se pedido, um
-- documento dela. Internas: textos entre a rede e a escola (sem GRANT ao
-- edumaps_leitor; o conselho vê só os totais).
CREATE TABLE clean.rede_pedidos (
  id              BIGSERIAL   PRIMARY KEY,
  tp_dependencia  SMALLINT    NOT NULL,
  co_municipio    INTEGER     NOT NULL,
  titulo          TEXT        NOT NULL CHECK (length(btrim(titulo)) BETWEEN 3 AND 120),
  motivo          TEXT        NOT NULL CHECK (length(btrim(motivo)) BETWEEN 3 AND 600),
  espera          TEXT        NOT NULL CHECK (espera IN ('documento', 'confirmacao')),
  prazo           DATE        NOT NULL,
  prazo_original  DATE        NOT NULL,
  prazo_alterado_em TIMESTAMPTZ,
  criado_por      BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  criado_em       TIMESTAMPTZ NOT NULL DEFAULT now(),
  cancelado_em    TIMESTAMPTZ,
  cancelado_por   BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL
);
CREATE INDEX rede_pedidos_rede_idx ON clean.rede_pedidos (tp_dependencia, co_municipio, prazo);
COMMENT ON TABLE clean.rede_pedidos IS
'#1031: os pedidos da rede às suas escolas (um documento ou uma confirmação), com prazo e motivo. O prazo original fica guardado quando a rede muda o prazo. Interna (sem GRANT ao leitor).';

CREATE TABLE clean.rede_pedidos_escolas (
  pedido_id       BIGINT      NOT NULL REFERENCES clean.rede_pedidos (id) ON DELETE CASCADE,
  cod_inep        BIGINT      NOT NULL,
  resposta        TEXT        CHECK (resposta IS NULL OR length(btrim(resposta)) BETWEEN 1 AND 1000),
  documento_id    BIGINT      REFERENCES clean.escola_documentos (id) ON DELETE SET NULL,
  documento_versao INTEGER,
  respondido_em   TIMESTAMPTZ,
  respondido_por  BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  PRIMARY KEY (pedido_id, cod_inep),
  CONSTRAINT rede_pedidos_escolas_resposta_ck CHECK ((respondido_em IS NULL) = (resposta IS NULL))
);
CREATE INDEX rede_pedidos_escolas_inep_idx ON clean.rede_pedidos_escolas (cod_inep);
COMMENT ON TABLE clean.rede_pedidos_escolas IS
'#1031: as escolas de cada pedido da rede e a resposta de cada uma (o texto, o documento anexado dos documentos da escola, quando e quem respondeu). Interna (sem GRANT ao leitor).';

COMMIT;
