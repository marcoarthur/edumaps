-- Deploy edumaps:mural_identidade to pg
-- requires: mural_rede
--
-- #980 (rodada PZ): a identidade da escola no Mural.
--   * os links das redes sociais da escola (só links, de domínios aceitos;
--     nunca o feed embutido);
--   * as imagens publicadas (na #980, só a capa; a galeria vem na #981):
--     sem pessoa identificável, com a declaração de quem enviou, o texto
--     alternativo e o arquivo já sem metadados. O arquivo vive no upload_dir;
--   * o pedido de retirada: qualquer pessoa, sem login; a imagem sai do ar no
--     primeiro pedido, até a escola ou a rede revisar;
--   * as redes sociais que a rede permite às suas escolas.
-- Internas (sem GRANT ao edumaps_leitor): o pedido guarda o motivo e a origem.

BEGIN;

CREATE TABLE clean.mural_identidade (
  cod_inep        bigint      PRIMARY KEY,
  links           jsonb       NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(links) = 'array'),
  atualizado_em   timestamptz NOT NULL DEFAULT now(),
  atualizado_por  bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL
);

COMMENT ON TABLE clean.mural_identidade IS
'#980 (PZ-03): os links das redes sociais da escola no Mural, [{rede, url}]. Só links de domínios aceitos; nunca o feed embutido.';

CREATE TABLE clean.mural_imagens (
  id               bigserial   PRIMARY KEY,
  cod_inep         bigint      NOT NULL,
  papel            text        NOT NULL CHECK (papel IN ('capa')),
  caminho          text        NOT NULL,
  mime             text        NOT NULL CHECK (mime IN ('image/jpeg', 'image/webp')),
  largura          integer     NOT NULL CHECK (largura > 0),
  altura           integer     NOT NULL CHECK (altura > 0),
  tamanho          integer     NOT NULL CHECK (tamanho > 0),
  sha1             text        NOT NULL,
  texto_alt        text        NOT NULL CHECK (length(btrim(texto_alt)) BETWEEN 10 AND 200),
  declaracao       text        NOT NULL,
  enviada_em       timestamptz NOT NULL DEFAULT now(),
  enviada_por      bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  retirada_em      timestamptz,
  retirada_por     text        CHECK (retirada_por IN ('pedido', 'rede')),
  retirada_gestor  bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  retirada_motivo  text,
  removida_em      timestamptz,
  CONSTRAINT mural_imagens_retirada_ck CHECK ((retirada_em IS NULL) = (retirada_por IS NULL))
);

CREATE UNIQUE INDEX mural_imagens_capa_un ON clean.mural_imagens (cod_inep) WHERE papel = 'capa' AND removida_em IS NULL;
CREATE INDEX mural_imagens_escola_ix ON clean.mural_imagens (cod_inep) WHERE removida_em IS NULL;

COMMENT ON TABLE clean.mural_imagens IS
'#980 (PZ-01, PZ-02, PZ-04, PZ-10): as imagens do Mural (a capa; a galeria na #981). Sem pessoa identificável, pela declaração de quem enviou. Fora do ar enquanto retirada_em não é NULL (pedido ou rede); removida_em: apagada (o arquivo também).';

CREATE TABLE clean.mural_imagem_pedidos (
  id             bigserial   PRIMARY KEY,
  imagem_id      bigint      NOT NULL REFERENCES clean.mural_imagens (id) ON DELETE CASCADE,
  motivo         text        NOT NULL CHECK (length(btrim(motivo)) BETWEEN 10 AND 1000),
  origem_hash    text        NOT NULL,
  criado_em      timestamptz NOT NULL DEFAULT now(),
  resolvido_em   timestamptz,
  resolvido_por  bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  decisao        text        CHECK (decisao IN ('repor', 'apagar'))
);

CREATE INDEX mural_imagem_pedidos_origem_ix ON clean.mural_imagem_pedidos (origem_hash, criado_em);
CREATE INDEX mural_imagem_pedidos_imagem_ix ON clean.mural_imagem_pedidos (imagem_id);

COMMENT ON TABLE clean.mural_imagem_pedidos IS
'#980 (PZ-08): os pedidos de retirada de imagem do Mural, sem login. O primeiro tira a imagem do ar até a escola ou a rede revisar. origem_hash: o limite por dia, sem guardar o IP.';

CREATE TABLE clean.mural_rede_redes_sociais (
  tp_dependencia  smallint    NOT NULL CHECK (tp_dependencia IN (2, 3)),
  co_municipio    integer     NOT NULL CHECK (co_municipio BETWEEN 1000000 AND 9999999),
  redes           text[]      NOT NULL,
  definido_em     timestamptz NOT NULL DEFAULT now(),
  definido_por    bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  PRIMARY KEY (tp_dependencia, co_municipio)
);

COMMENT ON TABLE clean.mural_rede_redes_sociais IS
'#980 (PZ-05): as redes sociais que as escolas da rede podem ligar no Mural. Sem linha: todas as aceitas.';

COMMIT;
