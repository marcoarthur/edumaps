-- Revert edumaps:ideb_esperado_indices from pg

BEGIN;

  DROP INDEX IF EXISTS clean.idx_inse_escola_recente;
  DROP INDEX IF EXISTS clean.idx_ideb_uf_etapa_rede_ano;

COMMIT;
