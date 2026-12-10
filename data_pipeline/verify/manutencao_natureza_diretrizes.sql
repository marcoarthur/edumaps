-- Verify edumaps:manutencao_natureza_diretrizes on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.manutencao_necessidades'::regclass
                  AND attname = 'natureza' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'sem clean.manutencao_necessidades.natureza';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.diretrizes_consultas'::regclass
                  AND attname = 'necessidade_id' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'sem clean.diretrizes_consultas.necessidade_id';
  END IF;
END $$;
