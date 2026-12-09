-- Verify edumaps:analytics_mv_criancas_idade on pg
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_criancas_idade') THEN
    RAISE EXCEPTION 'analytics.mv_criancas_idade ausente';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'analytics.mv_criancas_idade', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em analytics.mv_criancas_idade';
  END IF;
  IF position('mv_criancas_idade' IN pg_get_functiondef('analytics.refresh_views_ingestao()'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'refresh_views_ingestao não refresca a mv_criancas_idade';
  END IF;
END $$;
