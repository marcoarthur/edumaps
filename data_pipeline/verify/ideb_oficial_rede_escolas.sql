-- Verify edumaps:ideb_oficial_rede_escolas on pg

BEGIN;

DO $$
BEGIN
    IF to_regclass('analytics.mv_rede_escolas') IS NULL THEN
        RAISE EXCEPTION 'ideb_oficial_rede_escolas: matview analytics.mv_rede_escolas ausente';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'analytics.mv_rede_escolas'::regclass
                    AND attname = 'ideb_origem_fund_i' AND NOT attisdropped) THEN
        RAISE EXCEPTION 'ideb_oficial_rede_escolas: coluna ideb_origem_fund_i ausente';
    END IF;
    IF position('ideb_redes' IN (SELECT definition FROM pg_matviews
                                  WHERE schemaname = 'analytics' AND matviewname = 'mv_rede_escolas')) = 0 THEN
        RAISE EXCEPTION 'ideb_oficial_rede_escolas: a MV não lê clean.ideb_redes';
    END IF;
END $$;

ROLLBACK;
