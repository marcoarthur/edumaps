-- Revert edumaps:mural_retirada_revisada from pg

BEGIN;

UPDATE clean.mural_imagem_pedidos SET decisao = 'repor' WHERE decisao = 'manter';
ALTER TABLE clean.mural_imagem_pedidos DROP CONSTRAINT mural_imagem_pedidos_decisao_check;
ALTER TABLE clean.mural_imagem_pedidos ADD CONSTRAINT mural_imagem_pedidos_decisao_check CHECK (decisao IN ('repor', 'apagar'));
ALTER TABLE clean.mural_imagens DROP COLUMN IF EXISTS revisada_pela, DROP COLUMN IF EXISTS revisada_por, DROP COLUMN IF EXISTS revisada_em;

COMMIT;
