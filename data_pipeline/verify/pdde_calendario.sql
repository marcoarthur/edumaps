-- Verify edumaps:pdde_calendario on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('analytics.pdde_calendario') IS NULL THEN
    RAISE EXCEPTION 'analytics.pdde_calendario ausente';
  END IF;
  PERFORM ano, mes_mediano, mes_p75, n_uex, versao FROM analytics.pdde_calendario WHERE false;
END $$;

ROLLBACK;
