-- Verify edumaps:ideb_esperado_indices on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.idx_inse_escola_recente') IS NULL OR to_regclass('clean.idx_ideb_uf_etapa_rede_ano') IS NULL THEN
    RAISE EXCEPTION 'índices do IDEB esperado ausentes';
  END IF;
END $$;

ROLLBACK;
