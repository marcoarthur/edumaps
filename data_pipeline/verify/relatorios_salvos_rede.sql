-- Verify edumaps:relatorios_salvos_rede on pg

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_attribute
     WHERE attrelid = 'clean.relatorios_salvos'::regclass
       AND attname = 'cod_inep' AND attnotnull
  ) THEN
    RAISE EXCEPTION 'clean.relatorios_salvos.cod_inep ainda é NOT NULL';
  END IF;
END $$;
