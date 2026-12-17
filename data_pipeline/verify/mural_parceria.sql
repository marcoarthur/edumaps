-- Verify edumaps:mural_parceria on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_parceria_publica') IS NULL OR to_regclass('clean.mural_contestacoes') IS NULL THEN
    RAISE EXCEPTION 'mural_parceria: faltam as tabelas';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND (has_table_privilege('edumaps_leitor', 'clean.mural_contestacoes', 'SELECT')
          OR has_table_privilege('edumaps_leitor', 'clean.mural_parceria_publica', 'SELECT')) THEN
    RAISE EXCEPTION 'mural_parceria: o edumaps_leitor não pode ler as tabelas internas do Mural';
  END IF;
END $$;
