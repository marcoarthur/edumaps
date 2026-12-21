-- Revert edumaps:censo_escolas_serie from pg

BEGIN;

DELETE FROM clean.import_metadata WHERE table_name = 'clean.censo_escolas_serie';
DROP TABLE IF EXISTS clean.censo_escolas_serie;

COMMIT;
