-- Revert edumaps:analytics_contexto_ideb_redes_no_limite from pg

BEGIN;

ALTER TABLE analytics.contexto_ideb_redes
  DROP COLUMN IF EXISTS no_limite,
  DROP COLUMN IF EXISTS no_limite_parcial;

COMMIT;
