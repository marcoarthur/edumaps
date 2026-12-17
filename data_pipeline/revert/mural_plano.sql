-- Revert edumaps:mural_plano from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_acao_publica;

COMMIT;
