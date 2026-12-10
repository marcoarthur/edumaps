-- Verify edumaps:clean_normas_pdde on pg
DO $$
BEGIN
  IF to_regclass('clean.norma') IS NULL OR to_regclass('clean.norma_trecho') IS NULL OR to_regclass('clean.norma_destinacao') IS NULL THEN
    RAISE EXCEPTION 'tabelas das normas do PDDE ausentes';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                  WHERE attrelid = 'clean.norma_trecho'::regclass AND attname = 'embedding' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'clean.norma_trecho sem embedding';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.norma_trecho', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em clean.norma_trecho';
  END IF;
END $$;
