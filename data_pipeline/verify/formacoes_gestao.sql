-- Verify edumaps:formacoes_gestao on pg

DO $$
BEGIN
  PERFORM id, nome, ofertante, url, carga_horaria, modalidade, gratuito, sg_uf, tp_dependencia, co_municipio,
          fonte, conferido_em, observacao, definido_por, definido_em
    FROM clean.formacoes_gestao WHERE false;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint
                  WHERE conrelid = 'clean.formacoes_gestao'::regclass AND conname = 'formacoes_gestao_escopo_ck') THEN
    RAISE EXCEPTION 'clean.formacoes_gestao sem o CHECK do escopo';
  END IF;
END $$;
