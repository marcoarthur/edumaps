-- Deploy edumaps:osm_feature_nomes_utf8 to pg
-- requires: associacoes_entorno
--
-- #945: as propriedades das feições do OSM foram gravadas com dupla
-- codificação (encode_json, em bytes, reencodado pelo DBD::Pg): "MarÃ§o" no
-- lugar de "Março". O código passa a gravar texto (to_json); esta change
-- conserta as linhas já gravadas, uma a uma: a que não volta pelo LATIN1
-- (não estava com dupla codificação) fica como está.

BEGIN;

DO $$
DECLARE
  r record;
  n int := 0;
BEGIN
  FOR r IN SELECT osm_type, osm_id, properties::text AS t
             FROM clean.osm_feature
            WHERE properties::text ~ '[ÃÂ][\u0080-¿]'
  LOOP
    BEGIN
      UPDATE clean.osm_feature
         SET properties = convert_from(convert_to(r.t, 'LATIN1'), 'UTF8')::jsonb
       WHERE osm_type = r.osm_type AND osm_id = r.osm_id;
      n := n + 1;
    EXCEPTION WHEN others THEN
      RAISE NOTICE 'osm_feature %/% não convertida: %', r.osm_type, r.osm_id, SQLERRM;
    END;
  END LOOP;
  RAISE NOTICE 'osm_feature: % linhas com os nomes consertados', n;
END $$;

COMMIT;
