-- Revert edumaps:clean_normas_trecho_busca from pg

BEGIN;

DROP INDEX IF EXISTS clean.norma_trecho_embedding_hnsw;
ALTER TABLE clean.norma_trecho DROP CONSTRAINT IF EXISTS norma_trecho_embedding_com_modelo;
ALTER TABLE clean.norma_trecho DROP COLUMN IF EXISTS embedding_modelo, DROP COLUMN IF EXISTS vedacao;

COMMIT;
