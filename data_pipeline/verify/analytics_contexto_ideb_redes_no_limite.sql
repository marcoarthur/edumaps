-- Verify edumaps:analytics_contexto_ideb_redes_no_limite on pg

BEGIN;

DO $$
BEGIN
  PERFORM no_limite, no_limite_parcial FROM analytics.contexto_ideb_redes WHERE false;
END $$;

ROLLBACK;
