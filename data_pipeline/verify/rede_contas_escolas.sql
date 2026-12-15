-- Verify edumaps:rede_contas_escolas on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.gestor_confirmacoes') IS NULL THEN
    RAISE EXCEPTION 'clean.gestor_confirmacoes ausente';
  END IF;
  IF to_regclass('clean.assessor_leituras') IS NULL THEN
    RAISE EXCEPTION 'clean.assessor_leituras ausente';
  END IF;
  PERFORM gestor_id, situacao, decidido_por, decidido_em FROM clean.gestor_confirmacoes WHERE false;
  PERFORM cod_inep, versao, lido_em FROM clean.assessor_leituras WHERE false;
  PERFORM ultimo_acesso_em FROM clean.gestores WHERE false;
  IF has_table_privilege('edumaps_leitor', 'clean.gestor_confirmacoes', 'SELECT')
     OR has_table_privilege('edumaps_leitor', 'clean.assessor_leituras', 'SELECT') THEN
    RAISE EXCEPTION 'tabelas internas não podem ser lidas pelo edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
