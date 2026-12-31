-- Verify edumaps:folha_acumulo on pg

DO $$
BEGIN
  PERFORM 1 FROM clean.folha_acumulo_pessoa LIMIT 1;
  PERFORM 1 FROM analytics.folha_acumulo_rede LIMIT 1;
  IF position('refresh_folha_acumulo' IN pg_get_functiondef('analytics.refresh_salario_rede()'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'analytics.refresh_salario_rede não recalcula o indício de acúmulo (#1117)';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.folha_acumulo_pessoa', 'SELECT') THEN
    RAISE EXCEPTION 'clean.folha_acumulo_pessoa (com nomes) legível pelo edumaps_leitor (#1117)';
  END IF;
END $$;
