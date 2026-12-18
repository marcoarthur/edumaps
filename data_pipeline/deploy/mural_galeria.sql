-- Deploy edumaps:mural_galeria to pg
-- requires: mural_identidade
--
-- #981 (rodada PZ): a galeria de imagens da escola no Mural.
--   * as imagens da galeria (papel 'galeria'): até 12 por escola, na ordem da
--     escola, com a data da foto; sem pessoa identificável, como a capa;
--   * a imagem pode ser ligada a uma entrada publicada (ação, meta, parceria,
--     PDDE) e aparece nela, com a data (PZ-06): evidência, não vitrine;
--   * a rede permite ou não a galeria às suas escolas (PZ-05). Desligada, a
--     galeria sai do ar; nada é apagado.
-- Internas (sem GRANT ao edumaps_leitor).

BEGIN;

ALTER TABLE clean.mural_imagens DROP CONSTRAINT mural_imagens_papel_check;
ALTER TABLE clean.mural_imagens ADD CONSTRAINT mural_imagens_papel_check CHECK (papel IN ('capa', 'galeria'));
ALTER TABLE clean.mural_imagens
  ADD COLUMN ordem      integer NOT NULL DEFAULT 0,
  ADD COLUMN entrada_id bigint  REFERENCES clean.mural_entradas (id) ON DELETE SET NULL,
  ADD COLUMN data_foto  date;

COMMENT ON COLUMN clean.mural_imagens.entrada_id IS
'#981 (PZ-06): a entrada publicada a que a imagem da galeria se liga (ação, meta, parceria, PDDE). A imagem aparece nela; com a entrada fora do ar, a imagem também sai.';
COMMENT ON COLUMN clean.mural_imagens.data_foto IS '#981: a data da foto, que a página mostra.';

CREATE TABLE clean.mural_rede_galeria (
  tp_dependencia  smallint    NOT NULL CHECK (tp_dependencia IN (2, 3)),
  co_municipio    integer     NOT NULL CHECK (co_municipio BETWEEN 1000000 AND 9999999),
  permitida       boolean     NOT NULL,
  definido_em     timestamptz NOT NULL DEFAULT now(),
  definido_por    bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  PRIMARY KEY (tp_dependencia, co_municipio)
);

COMMENT ON TABLE clean.mural_rede_galeria IS
'#981 (PZ-05): se as escolas da rede podem ter a galeria no Mural. Sem linha: permitida. Desligada: a galeria sai do ar, nada é apagado.';

COMMIT;
