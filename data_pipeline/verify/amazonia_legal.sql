-- Verify edumaps:amazonia_legal on pg

BEGIN;

DO $$
BEGIN
  IF (SELECT count(*) FROM clean.amazonia_legal) < 770 THEN
    RAISE EXCEPTION 'clean.amazonia_legal com menos de 770 municípios';
  END IF;
  IF (SELECT count(*) FROM clean.amazonia_legal WHERE sigla_uf = 'MA') NOT BETWEEN 150 AND 216 THEN
    RAISE EXCEPTION 'clean.amazonia_legal: o MA deveria entrar em parte';
  END IF;
END $$;

ROLLBACK;
