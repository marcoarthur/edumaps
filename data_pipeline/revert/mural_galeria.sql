-- Revert edumaps:mural_galeria from pg

BEGIN;

DROP TABLE IF EXISTS clean.mural_rede_galeria;
DELETE FROM clean.mural_imagem_pedidos WHERE imagem_id IN (SELECT id FROM clean.mural_imagens WHERE papel = 'galeria');
DELETE FROM clean.mural_imagens WHERE papel = 'galeria';
ALTER TABLE clean.mural_imagens DROP COLUMN IF EXISTS data_foto, DROP COLUMN IF EXISTS entrada_id, DROP COLUMN IF EXISTS ordem;
ALTER TABLE clean.mural_imagens DROP CONSTRAINT mural_imagens_papel_check;
ALTER TABLE clean.mural_imagens ADD CONSTRAINT mural_imagens_papel_check CHECK (papel IN ('capa'));

COMMIT;
