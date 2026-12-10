-- Verify edumaps:clean_normas_trecho_base on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                  WHERE attrelid = 'clean.norma_trecho'::regclass AND attname = 'base' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'clean.norma_trecho sem a coluna base';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'norma_trecho_base_ou_vedacao') THEN
    RAISE EXCEPTION 'sem a restrição norma_trecho_base_ou_vedacao';
  END IF;
END $$;
