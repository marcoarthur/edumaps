-- Verify edumaps:folha_escola_ano_pedaco_menor on pg

DO $$
BEGIN
  IF position('100000' IN pg_get_functiondef('analytics.refresh_folha_escola_ano(integer)'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'analytics.refresh_folha_escola_ano ainda em pedaços de 2 dígitos do INEP (#1026)';
  END IF;
END $$;
