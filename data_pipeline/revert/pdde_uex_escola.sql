-- Revert edumaps:pdde_uex_escola from pg

BEGIN;

DROP TABLE IF EXISTS analytics.pdde_escola_mes;
DROP TABLE IF EXISTS clean.uex_escola_auditoria;
DROP TABLE IF EXISTS clean.uex_escola_confirmacao;
DROP TABLE IF EXISTS clean.uex_escola_sugestao;

COMMIT;
