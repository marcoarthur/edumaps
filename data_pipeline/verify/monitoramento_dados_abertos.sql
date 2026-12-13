-- Verify edumaps:monitoramento_dados_abertos on pg

DO $$
BEGIN
  IF to_regclass('analytics.monitoramento_estado') IS NULL
     OR to_regclass('analytics.monitoramento_execucoes') IS NULL
     OR to_regclass('analytics.datasets_monitorados') IS NULL THEN
    RAISE EXCEPTION 'tabelas do monitoramento de dados abertos ausentes';
  END IF;
END $$;
