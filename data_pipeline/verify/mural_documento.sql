-- Verify edumaps:mural_documento on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_documento_publico') IS NULL THEN
    RAISE EXCEPTION 'mural_documento: falta clean.mural_documento_publico';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_documento_publico', 'SELECT') THEN
    RAISE EXCEPTION 'mural_documento: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
