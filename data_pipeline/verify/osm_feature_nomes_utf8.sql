-- Verify edumaps:osm_feature_nomes_utf8 on pg
--
-- Nenhuma feição com dupla codificação que ainda volte pelo LATIN1.

DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT osm_type, osm_id, properties::text AS t
             FROM clean.osm_feature
            WHERE properties::text ~ '[ÃÂ][\u0080-¿]'
  LOOP
    BEGIN
      PERFORM convert_from(convert_to(r.t, 'LATIN1'), 'UTF8');
    EXCEPTION WHEN others THEN
      CONTINUE;
    END;
    RAISE EXCEPTION 'osm_feature %/% ainda com dupla codificação', r.osm_type, r.osm_id;
  END LOOP;
END $$;
