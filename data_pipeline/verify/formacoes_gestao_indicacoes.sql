-- Verify edumaps:formacoes_gestao_indicacoes on pg

BEGIN;

DO $$
BEGIN
  PERFORM formacao_id, tp_dependencia, co_municipio, indicada_em, definido_por
     FROM clean.formacoes_gestao_indicacoes WHERE false;
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'edumaps_leitor')
     AND has_table_privilege('edumaps_leitor', 'clean.formacoes_gestao_indicacoes', 'SELECT') THEN
    RAISE EXCEPTION 'clean.formacoes_gestao_indicacoes não pode ter SELECT do edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
