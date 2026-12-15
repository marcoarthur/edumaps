-- Revert edumaps:rede_politicas_adesao from pg

BEGIN;

DROP TABLE IF EXISTS clean.rede_politicas_adesao;

COMMIT;
