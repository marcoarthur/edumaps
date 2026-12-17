-- Verify edumaps:mural_reuniao on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_reuniao_publica') IS NULL THEN
    RAISE EXCEPTION 'mural_reuniao: falta clean.mural_reuniao_publica';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_reuniao_publica', 'SELECT') THEN
    RAISE EXCEPTION 'mural_reuniao: o edumaps_leitor não pode ler a tabela interna do Mural';
  END IF;
END $$;
