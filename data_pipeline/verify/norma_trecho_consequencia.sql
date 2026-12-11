-- Verify edumaps:norma_trecho_consequencia on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'clean' AND table_name = 'norma_trecho' AND column_name = 'consequencia') THEN
    RAISE EXCEPTION 'sem a coluna clean.norma_trecho.consequencia';
  END IF;
END $$;
