-- Deploy edumaps:clean_normas_trecho_busca to pg
-- requires: clean_normas_pdde
--
-- #839 (épico #837, peça 2): o que a busca nas normas precisa nos trechos.
--   * embedding_modelo: o modelo que fez o vetor (o de um modelo não se
--     compara com o de outro; a busca só usa os do modelo da pergunta);
--   * vedacao: o trecho proíbe (o texto dele ou o do dispositivo pai diz
--     "é vedada", "proibições"…), marcado na leitura do PDF. As vedações
--     das normas da ação vão TODAS ao classificador, não só as que a busca
--     acha: o erro "há base" quando a norma veda é o mais grave;
--   * o índice HNSW do cosseno.

BEGIN;

ALTER TABLE clean.norma_trecho
  ADD COLUMN embedding_modelo text,
  ADD COLUMN vedacao boolean NOT NULL DEFAULT false;

-- vetor de antes desta change não diz o modelo: sai, e o job refaz
UPDATE clean.norma_trecho SET embedding = NULL WHERE embedding IS NOT NULL;

ALTER TABLE clean.norma_trecho ADD CONSTRAINT norma_trecho_embedding_com_modelo
  CHECK ((embedding IS NULL) = (embedding_modelo IS NULL));

CREATE INDEX norma_trecho_embedding_hnsw ON clean.norma_trecho
  USING hnsw (embedding vector_cosine_ops);

COMMENT ON COLUMN clean.norma_trecho.embedding_modelo IS
  'O modelo que fez o embedding (nome canônico, ex.: bge-m3), gravado com o vetor pelo job NormasPddeEmbed (#839).';
COMMENT ON COLUMN clean.norma_trecho.vedacao IS
  'O trecho proíbe: o texto dele ou o do dispositivo pai ("§ 2º É vedada a aplicação … em:") fala em vedação ou proibição. Marcado na leitura (#839).';

COMMIT;
