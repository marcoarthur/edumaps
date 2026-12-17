-- Revert edumaps:mural_rede from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_periodos_eleitorais;
DROP TABLE IF EXISTS clean.mural_suspensoes;

COMMIT;
