-- Verify edumaps:folha_efetivos on pg

DO $$
BEGIN
  PERFORM 1 FROM analytics.folha_efetivos_rede LIMIT 1;
  IF position('refresh_folha_efetivos_municipio' IN pg_get_functiondef('analytics.refresh_folha_equipe(integer)'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'analytics.refresh_folha_equipe não recalcula os efetivos (#1121)';
  END IF;
END $$;
