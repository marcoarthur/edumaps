-- Verify edumaps:assessor_apontes on pg

DO $$
BEGIN
  IF to_regclass('clean.assessor_apontes') IS NULL THEN
    RAISE EXCEPTION 'sem a tabela clean.assessor_apontes';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.assessor_apontes', 'SELECT') THEN
    RAISE EXCEPTION 'o edumaps_leitor não pode ler clean.assessor_apontes (dado da escola)';
  END IF;
END $$;
