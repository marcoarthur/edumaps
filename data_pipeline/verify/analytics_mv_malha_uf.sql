-- Verify edumaps:analytics_mv_malha_uf on pg
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_malha_uf') THEN
    RAISE EXCEPTION 'analytics.mv_malha_uf ausente';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                  WHERE attrelid = 'analytics.mv_malha_uf'::regclass AND attname = 'nm_rgint' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'analytics.mv_malha_uf sem a região intermediária';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'analytics.mv_malha_uf', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em analytics.mv_malha_uf';
  END IF;
END $$;
