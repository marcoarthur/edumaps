-- Revert edumaps:analytics_contexto_ideb_redes_parcial from pg

BEGIN;

ALTER TABLE analytics.contexto_ideb_redes
  DROP COLUMN IF EXISTS rho_parcial,
  DROP COLUMN IF EXISTS ic_parcial_inf,
  DROP COLUMN IF EXISTS ic_parcial_sup,
  DROP COLUMN IF EXISTS n_parcial,
  DROP COLUMN IF EXISTS tipo_parcial;

COMMIT;
