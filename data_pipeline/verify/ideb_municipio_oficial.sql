-- Verify edumaps:ideb_municipio_oficial on pg

BEGIN;

DO $$
BEGIN
    IF to_regclass('analytics.mv_municipios_consolidado') IS NULL THEN
        RAISE EXCEPTION 'ideb_municipio_oficial: matview analytics.mv_municipios_consolidado ausente';
    END IF;
    IF position('ideb_redes' IN (SELECT definition FROM pg_matviews
                                  WHERE schemaname = 'analytics' AND matviewname = 'mv_municipios_consolidado')) = 0 THEN
        RAISE EXCEPTION 'ideb_municipio_oficial: a MV não lê clean.ideb_redes';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'analytics.mv_municipios_consolidado'::regclass
                    AND attname = 'ideb_fund_i' AND NOT attisdropped) THEN
        RAISE EXCEPTION 'ideb_municipio_oficial: coluna ideb_fund_i ausente';
    END IF;
END $$;

ROLLBACK;
