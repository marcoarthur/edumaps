-- Verify edumaps:mural_publico on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_entradas') IS NULL OR to_regclass('clean.mural_auditoria') IS NULL THEN
    RAISE EXCEPTION 'mural_publico: faltam as tabelas do Mural';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_entradas', 'SELECT') THEN
    RAISE EXCEPTION 'mural_publico: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
