-- Verify edumaps:pdde_uex on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.pdde_uex') IS NULL THEN
    RAISE EXCEPTION 'clean.pdde_uex ausente';
  END IF;
  PERFORM cnpj_uex, nome_uex, codigo_ibge, uf, codigo_siafi, acao, nome_acao, ano_mes, valor, origem_municipio
    FROM clean.pdde_uex WHERE false;
END $$;

ROLLBACK;
