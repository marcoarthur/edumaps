-- Verify edumaps:autoavaliacao_indique on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.autoavaliacoes') IS NULL OR to_regclass('clean.autoavaliacao_cores') IS NULL
     OR to_regclass('clean.autoavaliacao_prioridades') IS NULL THEN
    RAISE EXCEPTION 'tabelas da autoavaliação ausentes';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.autoavaliacoes', 'SELECT')
     OR has_table_privilege('edumaps_leitor', 'clean.autoavaliacao_cores', 'SELECT')
     OR has_table_privilege('edumaps_leitor', 'clean.autoavaliacao_prioridades', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor não pode ler a autoavaliação';
  END IF;
END $$;

ROLLBACK;
