-- Verify edumaps:mural_galeria on pg

DO $$
BEGIN
  IF to_regclass('clean.mural_rede_galeria') IS NULL THEN
    RAISE EXCEPTION 'mural_galeria: falta clean.mural_rede_galeria';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.mural_imagens'::regclass AND attname = 'entrada_id' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'mural_galeria: falta clean.mural_imagens.entrada_id';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.mural_rede_galeria', 'SELECT') THEN
    RAISE EXCEPTION 'mural_galeria: o edumaps_leitor não pode ler clean.mural_rede_galeria';
  END IF;
END $$;
