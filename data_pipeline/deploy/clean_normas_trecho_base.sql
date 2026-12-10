-- Deploy edumaps:clean_normas_trecho_base to pg
-- requires: clean_normas_trecho_busca
--
-- #840 (épico #837): o método diretrizes-v2. A marca `base`: o trecho
-- autoriza um tipo de despesa (o art. 4º da 15/2021, o rol exemplificativo
-- da 6/2023, o art. 7º da 24/2025…). Curada no manifesto das normas
-- (data_pipeline/normas/pdde.yml, `base:`), não adivinhada pelo texto: o
-- Termo de Doação e o tombamento dos bens falam em "doação" e não
-- autorizam despesa nenhuma. "Há base" só vale citando um trecho `base`.

BEGIN;

ALTER TABLE clean.norma_trecho ADD COLUMN base boolean NOT NULL DEFAULT false;

-- o mesmo trecho não autoriza e proíbe
ALTER TABLE clean.norma_trecho ADD CONSTRAINT norma_trecho_base_ou_vedacao
  CHECK (NOT (base AND vedacao));

COMMENT ON COLUMN clean.norma_trecho.base IS
  'O trecho autoriza um tipo de despesa: os dispositivos listados em `base:` no manifesto das normas, fora as vedações (#840, método diretrizes-v2). A resposta "há base" precisa citar um deles.';

COMMIT;
