-- Verify edumaps:folha_equipe on pg

DO $$
BEGIN
  PERFORM 1 FROM analytics.folha_equipe_escola LIMIT 1;
  IF analytics.folha_funcao('Profissionais do magistério', 'x') <> 'magisterio'
     OR analytics.folha_funcao('Outros profissionais da educação', 'Auxiliar/Assistente Educacional') <> 'auxiliar' THEN
    RAISE EXCEPTION 'analytics.folha_funcao agrupa errado (#1116)';
  END IF;
  IF position('refresh_folha_equipe' IN pg_get_functiondef('analytics.refresh_salario_rede()'::regprocedure)) = 0 THEN
    RAISE EXCEPTION 'analytics.refresh_salario_rede não recalcula a equipe das escolas (#1116)';
  END IF;
END $$;
