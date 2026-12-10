-- Verify edumaps:clean_normas_trecho_busca on pg

DO $$
BEGIN
  IF (SELECT count(*) FROM pg_attribute
       WHERE attrelid = 'clean.norma_trecho'::regclass AND attname IN ('embedding_modelo', 'vedacao') AND NOT attisdropped) <> 2 THEN
    RAISE EXCEPTION 'clean.norma_trecho sem as colunas embedding_modelo e vedacao';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE schemaname = 'clean' AND indexname = 'norma_trecho_embedding_hnsw') THEN
    RAISE EXCEPTION 'sem o índice HNSW de clean.norma_trecho';
  END IF;
END $$;
