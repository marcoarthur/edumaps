-- Verify edumaps:folha_escola_ano on pg

DO $$
BEGIN
  IF to_regclass('analytics.folha_escola_ano') IS NULL THEN
    RAISE EXCEPTION 'folha_escola_ano: falta a tabela';
  END IF;
  IF to_regprocedure('analytics.refresh_folha_escola_ano(integer)') IS NULL THEN
    RAISE EXCEPTION 'folha_escola_ano: falta a função de recálculo';
  END IF;
  IF position('refresh_folha_escola_ano' IN pg_get_functiondef('analytics.refresh_salario_rede()'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'folha_escola_ano: refresh_salario_rede() não atualiza a folha por escola';
  END IF;
  IF EXISTS (SELECT 1 FROM analytics.mv_folha_mes WHERE cod_inep <> 99999999)
     AND NOT EXISTS (SELECT 1 FROM analytics.folha_escola_ano) THEN
    RAISE EXCEPTION 'folha_escola_ano: há folha e a tabela está vazia';
  END IF;
END $$;
