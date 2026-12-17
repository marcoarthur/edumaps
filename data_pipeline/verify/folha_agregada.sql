-- Verify edumaps:folha_agregada on pg

DO $$
BEGIN
  IF to_regclass('analytics.mv_folha_mes_pk') IS NULL OR to_regclass('analytics.mv_folha_mes_municipio_pk') IS NULL THEN
    RAISE EXCEPTION 'folha_agregada: faltam as MVs ou os índices únicos';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_folha_mes' AND ispopulated) THEN
    RAISE EXCEPTION 'folha_agregada: analytics.mv_folha_mes não populada';
  END IF;
  IF position('mv_folha_mes' IN pg_get_functiondef('analytics.refresh_salario_rede()'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'folha_agregada: refresh_salario_rede() não atualiza a folha agregada';
  END IF;
END $$;
