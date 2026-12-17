-- Verify edumaps:mural_consulta on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_consulta_publica') IS NULL THEN
    RAISE EXCEPTION 'mural_consulta: falta clean.mural_consulta_publica';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_consulta_publica', 'SELECT') THEN
    RAISE EXCEPTION 'mural_consulta: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
