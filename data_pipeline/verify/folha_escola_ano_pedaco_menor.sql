-- Verify edumaps:folha_escola_ano_pedaco_menor on pg

DO $$
BEGIN
  IF position('10000 +' IN pg_get_functiondef('analytics.refresh_folha_escola_ano_pedaco(integer, integer)'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'analytics.refresh_folha_escola_ano_pedaco ainda em pedaços de 2 ou 3 dígitos do INEP (#1026)';
  END IF;
END $$;
