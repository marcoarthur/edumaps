-- Revert edumaps:folha_efetivos from pg

BEGIN;

CREATE OR REPLACE FUNCTION analytics.refresh_folha_equipe(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE r record;
BEGIN
  IF p_ano IS NULL THEN
    DELETE FROM analytics.folha_equipe_escola WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
  END IF;
  FOR r IN SELECT DISTINCT ano, cod_municipio::text AS cod6 FROM clean.remuneracao_municipal
            WHERE p_ano IS NULL OR ano = p_ano ORDER BY 1, 2 LOOP
    PERFORM analytics.refresh_folha_equipe_municipio(r.ano, r.cod6);
  END LOOP;
END;
$f$;

DROP FUNCTION analytics.refresh_folha_efetivos_municipio(integer, text);
DROP TABLE analytics.folha_efetivos_rede;

COMMIT;
