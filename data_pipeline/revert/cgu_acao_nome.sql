-- Revert edumaps:cgu_acao_nome from pg

BEGIN;

DROP TABLE IF EXISTS clean.cgu_acao_nome;

COMMIT;
