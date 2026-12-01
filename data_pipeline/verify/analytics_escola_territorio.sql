-- Verify edumaps:analytics_escola_territorio on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('analytics.escola_territorio') IS NULL THEN
    RAISE EXCEPTION 'analytics.escola_territorio ausente';
  END IF;
  IF to_regprocedure('analytics.refresh_escola_territorio(integer,text,bigint[])') IS NULL THEN
    RAISE EXCEPTION 'analytics.refresh_escola_territorio ausente';
  END IF;
  PERFORM co_entidade, nu_ano_censo, codigo_ibge, codigo_setor, motivo_sem_setor, setor_suprimido,
          renda_media, pct_preta, pct_analfabeto_15mais, pct_esgoto_inadequado, pct_agua_sem_rede, versao
    FROM analytics.escola_territorio WHERE false;
END $$;

ROLLBACK;
