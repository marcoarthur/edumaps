-- Verify edumaps:mural_rede on pg

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['clean.mural_suspensoes', 'clean.mural_periodos_eleitorais'] LOOP
    IF to_regclass(t) IS NULL THEN
      RAISE EXCEPTION 'mural_rede: falta %', t;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
       AND has_table_privilege('edumaps_leitor', t, 'SELECT') THEN
      RAISE EXCEPTION 'mural_rede: o edumaps_leitor não pode ler %', t;
    END IF;
  END LOOP;
END $$;
