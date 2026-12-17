-- Verify edumaps:mural_pdde on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_pdde_publico') IS NULL THEN
    RAISE EXCEPTION 'mural_pdde: falta clean.mural_pdde_publico';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_pdde_publico', 'SELECT') THEN
    RAISE EXCEPTION 'mural_pdde: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
