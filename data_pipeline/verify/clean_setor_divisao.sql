-- Verify edumaps:clean_setor_divisao on pg
DO $$
BEGIN
  IF to_regclass('clean.setor_divisao') IS NULL THEN
    RAISE EXCEPTION 'clean.setor_divisao ausente';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_matviews WHERE schemaname = 'analytics' AND matviewname = 'mv_divisao_municipio') THEN
    RAISE EXCEPTION 'analytics.mv_divisao_municipio ausente';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute
                  WHERE attrelid = 'analytics.mv_divisao_municipio'::regclass AND attname = 'geojson' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'analytics.mv_divisao_municipio sem geojson';
  END IF;
  IF NOT has_table_privilege('edumaps_leitor', 'clean.setor_divisao', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor sem SELECT em clean.setor_divisao';
  END IF;
END $$;
