-- Revert edumaps:censo_matriculas_serie from pg

BEGIN;

DELETE FROM clean.import_metadata WHERE table_name = 'clean.censo_matriculas_serie';
DROP TABLE IF EXISTS clean.censo_matriculas_serie;

COMMIT;
