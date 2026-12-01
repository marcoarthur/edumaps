-- Verify edumaps:analytics_contexto_ideb_redes on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('analytics.contexto_ideb_redes') IS NULL THEN
    RAISE EXCEPTION 'analytics.contexto_ideb_redes ausente';
  END IF;
  PERFORM codigo_ibge, uf, porte, municipio, etapa, fator, n, rho, pearson, ic_inf, ic_sup, tipo, esperado, edicao_ideb, versao
    FROM analytics.contexto_ideb_redes WHERE false;
END $$;

ROLLBACK;
