-- Verify edumaps:diretrizes_consultas on pg

DO $$
BEGIN
  IF to_regclass('clean.diretrizes_consultas') IS NULL THEN
    RAISE EXCEPTION 'sem a tabela clean.diretrizes_consultas';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.diretrizes_consultas', 'SELECT') THEN
    RAISE EXCEPTION 'o edumaps_leitor não pode ler clean.diretrizes_consultas (dado da escola)';
  END IF;
END $$;
