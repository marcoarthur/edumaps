-- Verify edumaps:associacoes_entorno on pg
DO $$
BEGIN
  IF to_regclass('clean.associacoes') IS NULL OR to_regclass('clean.receita_municipio') IS NULL THEN
    RAISE EXCEPTION 'faltam clean.associacoes ou clean.receita_municipio';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.associacoes', 'SELECT') THEN
    RAISE EXCEPTION 'clean.associacoes não deve ser legível pelo edumaps_leitor (OS-06)';
  END IF;
END $$;
