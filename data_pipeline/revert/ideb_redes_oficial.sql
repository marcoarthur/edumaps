-- Revert edumaps:ideb_redes_oficial from pg

BEGIN;

  DROP TABLE IF EXISTS clean.ideb_redes;

COMMIT;
