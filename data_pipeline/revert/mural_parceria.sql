-- Revert edumaps:mural_parceria from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_contestacoes;
DROP TABLE IF EXISTS clean.mural_parceria_publica;

COMMIT;
