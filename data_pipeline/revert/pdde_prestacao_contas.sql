-- Revert edumaps:pdde_prestacao_contas from pg

BEGIN;

ALTER TABLE clean.planos_acoes
  DROP COLUMN IF EXISTS documento_fiscal,
  DROP COLUMN IF EXISTS fornecedor_cnpj,
  DROP COLUMN IF EXISTS fornecedor_nome,
  DROP COLUMN IF EXISTS natureza;
ALTER TABLE clean.pdde_fnde_repasse
  DROP COLUMN IF EXISTS pc_texto,
  DROP COLUMN IF EXISTS cadastro_texto;
DROP TABLE IF EXISTS clean.rede_pdde_prazos;

COMMIT;
