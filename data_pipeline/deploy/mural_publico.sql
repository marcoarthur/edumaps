-- Deploy edumaps:mural_publico to pg
-- requires: gestor_pesquisas
--
-- #953 (épico #962): o Mural Público da Escola. A escola publica, numa página
-- aberta, uma projeção do que já registra na gestão (ação, meta, documento,
-- parceria, reunião, consulta, demonstrativo do PDDE).
--
-- Guarda-se a PROJEÇÃO publicada, não só um ponteiro (MP-09): apagar a origem
-- na gestão (que apaga em cascata) não apaga o que foi ao ar. A entrada sai do
-- feed e fica como histórico interno, com quem publicou e quando.
--
-- Interna: a leitura pública passa pela API, que só devolve as publicadas.
-- Sem GRANT ao edumaps_leitor (nome na lista de sensíveis de leitor_grants.t).

BEGIN;

CREATE TABLE clean.mural_entradas (
  id                   bigserial PRIMARY KEY,
  cod_inep             bigint      NOT NULL,
  tipo                 text        NOT NULL
                       CHECK (tipo IN ('acao','meta','documento','parceria','reuniao','consulta','pdde')),
  origem_id            bigint      NOT NULL,
  estado               text        NOT NULL DEFAULT 'publicado'
                       CHECK (estado IN ('publicado','despublicado','historico')),
  conteudo             jsonb       NOT NULL,
  primeira_publicacao  timestamptz NOT NULL DEFAULT now(),
  publicado_em         timestamptz NOT NULL DEFAULT now(),
  atualizado_em        timestamptz NOT NULL DEFAULT now(),
  publicado_por        bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  despublicado_em      timestamptz,
  despublicado_por     bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  UNIQUE (cod_inep, tipo, origem_id)
);

CREATE INDEX mural_entradas_feed ON clean.mural_entradas (cod_inep, publicado_em DESC) WHERE estado = 'publicado';

COMMENT ON TABLE clean.mural_entradas IS
'#953: as entradas do Mural Público da escola. conteudo é a projeção publicada do objeto de origem da gestão (tipo, origem_id), já filtrada (sem dado pessoal). Estados: publicado (no feed), despublicado (o gestor tirou), historico (a origem foi apagada; não sai no feed). primeira_publicacao fica; publicado_em é a última publicação.';

CREATE TABLE clean.mural_auditoria (
  id          bigserial PRIMARY KEY,
  entrada_id  bigint      NOT NULL REFERENCES clean.mural_entradas (id) ON DELETE CASCADE,
  acao        text        NOT NULL CHECK (acao IN ('publicou','despublicou','atualizou','virou_historico')),
  gestor_id   bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  em          timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX mural_auditoria_entrada ON clean.mural_auditoria (entrada_id, em);

COMMENT ON TABLE clean.mural_auditoria IS
'#953: quem publicou, despublicou ou atualizou cada entrada do Mural, e quando (o direito de arrependimento é imediato, o registro fica).';

COMMIT;
