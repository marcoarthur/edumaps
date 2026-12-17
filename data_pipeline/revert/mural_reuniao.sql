-- Revert edumaps:mural_reuniao from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_reuniao_publica;

COMMIT;
