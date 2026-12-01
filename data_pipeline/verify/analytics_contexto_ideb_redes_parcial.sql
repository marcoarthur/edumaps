-- Verify edumaps:analytics_contexto_ideb_redes_parcial on pg

BEGIN;

DO $$
BEGIN
  PERFORM rho_parcial, ic_parcial_inf, ic_parcial_sup, n_parcial, tipo_parcial FROM analytics.contexto_ideb_redes WHERE false;
END $$;

ROLLBACK;
