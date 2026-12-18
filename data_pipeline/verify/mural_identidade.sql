-- Verify edumaps:mural_identidade on pg

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['clean.mural_identidade', 'clean.mural_imagens', 'clean.mural_imagem_pedidos', 'clean.mural_rede_redes_sociais'] LOOP
    IF to_regclass(t) IS NULL THEN
      RAISE EXCEPTION 'mural_identidade: falta %', t;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
       AND has_table_privilege('edumaps_leitor', t, 'SELECT') THEN
      RAISE EXCEPTION 'mural_identidade: o edumaps_leitor não pode ler %', t;
    END IF;
  END LOOP;
END $$;
