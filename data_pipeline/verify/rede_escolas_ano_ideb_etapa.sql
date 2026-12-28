-- Verify edumaps:rede_escolas_ano_ideb_etapa on pg

BEGIN;

DO $$
DECLARE
    c text;
BEGIN
    IF to_regclass('analytics.mv_rede_escolas') IS NULL THEN
        RAISE EXCEPTION 'rede_escolas_ano_ideb_etapa: matview analytics.mv_rede_escolas ausente';
    END IF;
    FOREACH c IN ARRAY ARRAY['ano_ideb_fund_i', 'ano_ideb_fund_ii', 'ano_ideb_medio', 'ideb_origem_fund_i'] LOOP
        IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'analytics.mv_rede_escolas'::regclass
                        AND attname = c AND NOT attisdropped) THEN
            RAISE EXCEPTION 'rede_escolas_ano_ideb_etapa: coluna % ausente', c;
        END IF;
    END LOOP;
END $$;

ROLLBACK;
