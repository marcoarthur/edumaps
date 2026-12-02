-- Verify edumaps:pdde_prestacao_contas on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.rede_pdde_prazos') IS NULL THEN
    RAISE EXCEPTION 'clean.rede_pdde_prazos ausente';
  END IF;
  PERFORM pc_texto, cadastro_texto FROM clean.pdde_fnde_repasse WHERE false;
  PERFORM documento_fiscal, fornecedor_cnpj, fornecedor_nome, natureza FROM clean.planos_acoes WHERE false;
  IF has_table_privilege('edumaps_leitor', 'clean.rede_pdde_prazos', 'SELECT') THEN
    RAISE EXCEPTION 'clean.rede_pdde_prazos não pode ser lida pelo edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
