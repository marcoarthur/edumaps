-- Deploy edumaps:mural_retirada_revisada to pg
-- requires: mural_galeria
--
-- #984 (rodada PE, PE-01): a revisão vale. Quando a escola ou a rede repõe
-- (ou mantém) uma imagem com pedido de retirada, a imagem fica revisada: os
-- pedidos seguintes vão à fila da escola e da rede, sem tirá-la do ar. A rede
-- segue podendo retirar. Um arquivo novo é uma linha nova, sem revisão.

BEGIN;

ALTER TABLE clean.mural_imagens
  ADD COLUMN revisada_em   timestamptz,
  ADD COLUMN revisada_por  bigint REFERENCES clean.gestores (id) ON DELETE SET NULL,
  ADD COLUMN revisada_pela text   CHECK (revisada_pela IN ('escola', 'rede'));

COMMENT ON COLUMN clean.mural_imagens.revisada_em IS
'#984 (PE-01): quando a escola ou a rede revisou um pedido de retirada e manteve a imagem. Revisada, a imagem fica no ar nos pedidos seguintes (eles vão à fila).';

ALTER TABLE clean.mural_imagem_pedidos DROP CONSTRAINT mural_imagem_pedidos_decisao_check;
ALTER TABLE clean.mural_imagem_pedidos ADD CONSTRAINT mural_imagem_pedidos_decisao_check
  CHECK (decisao IN ('repor', 'apagar', 'manter'));

COMMIT;
