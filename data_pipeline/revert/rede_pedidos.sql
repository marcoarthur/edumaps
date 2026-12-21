-- Revert edumaps:rede_pedidos from pg

BEGIN;

DROP TABLE IF EXISTS clean.rede_pedidos_escolas;
DROP TABLE IF EXISTS clean.rede_pedidos;

COMMIT;
