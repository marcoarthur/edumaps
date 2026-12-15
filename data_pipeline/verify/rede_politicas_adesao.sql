-- Verify edumaps:rede_politicas_adesao on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.rede_politicas_adesao') IS NULL THEN
    RAISE EXCEPTION 'clean.rede_politicas_adesao ausente';
  END IF;
  PERFORM tp_dependencia, co_municipio, politica, aderiu, data_adesao, informado_por, informado_em
     FROM clean.rede_politicas_adesao WHERE false;
  IF has_table_privilege('edumaps_leitor', 'clean.rede_politicas_adesao', 'SELECT') THEN
    RAISE EXCEPTION 'clean.rede_politicas_adesao não pode ser lida pelo edumaps_leitor';
  END IF;
END $$;

ROLLBACK;
