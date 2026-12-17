-- Verify edumaps:mural_plano on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_acao_publica') IS NULL THEN
    RAISE EXCEPTION 'mural_plano: falta clean.mural_acao_publica';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_acao_publica', 'SELECT') THEN
    RAISE EXCEPTION 'mural_plano: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
