-- Verify edumaps:mural_retirada_revisada on pg

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.mural_imagens'::regclass AND attname = 'revisada_em' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'mural_retirada_revisada: falta clean.mural_imagens.revisada_em';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'mural_imagem_pedidos_decisao_check'
                  AND pg_get_constraintdef(oid) LIKE '%manter%') THEN
    RAISE EXCEPTION 'mural_retirada_revisada: a decisão ''manter'' não é aceita';
  END IF;
END $$;
