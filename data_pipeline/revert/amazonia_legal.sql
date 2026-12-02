-- Revert edumaps:amazonia_legal from pg

BEGIN;

DELETE FROM clean.import_metadata WHERE table_name = 'clean.amazonia_legal';
DROP TABLE IF EXISTS clean.amazonia_legal;

COMMIT;
