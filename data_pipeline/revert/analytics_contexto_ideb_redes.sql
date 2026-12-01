-- Revert edumaps:analytics_contexto_ideb_redes from pg

BEGIN;

DROP TABLE IF EXISTS analytics.contexto_ideb_redes;

COMMIT;
