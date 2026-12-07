-- Revert edumaps:censo_matriculas_serie_rede from pg

BEGIN;

DROP INDEX IF EXISTS clean.idx_censo_matriculas_serie_municipio;
ALTER TABLE clean.censo_matriculas_serie
  DROP COLUMN IF EXISTS tp_dependencia,
  DROP COLUMN IF EXISTS co_municipio;

COMMIT;
