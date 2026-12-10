-- Revert edumaps:clean_normas_pdde from pg
BEGIN;

DROP TABLE clean.norma_destinacao;
DROP TABLE clean.norma_trecho;
DROP TABLE clean.norma;

COMMIT;
