-- Revert edumaps:mural_identidade from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_rede_redes_sociais;
DROP TABLE IF EXISTS clean.mural_imagem_pedidos;
DROP TABLE IF EXISTS clean.mural_imagens;
DROP TABLE IF EXISTS clean.mural_identidade;

COMMIT;
