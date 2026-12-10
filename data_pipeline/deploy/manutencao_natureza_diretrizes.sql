-- Deploy edumaps:manutencao_natureza_diretrizes to pg
-- requires: manutencao_escola
-- requires: diretrizes_consultas
--
-- #840 (épico #837), parte 2: o plano de manutenção ganha a natureza da
-- despesa (custeio ou capital, como a ação do plano) e a consulta às normas
-- do PDDE passa a se ligar também à necessidade. Quando a necessidade vira
-- ação, a natureza e a consulta vão junto.

BEGIN;

ALTER TABLE clean.manutencao_necessidades
  ADD COLUMN natureza text CHECK (natureza IS NULL OR natureza IN ('custeio', 'capital'));

COMMENT ON COLUMN clean.manutencao_necessidades.natureza IS
  'custeio | capital (a classificação do PDDE). Nulo: não informada. Vai para a ação quando a necessidade vira ação do plano.';

ALTER TABLE clean.diretrizes_consultas
  ADD COLUMN necessidade_id bigint REFERENCES clean.manutencao_necessidades (id) ON DELETE SET NULL;

CREATE INDEX idx_diretrizes_consultas_necessidade
  ON clean.diretrizes_consultas (necessidade_id, criado_em DESC) WHERE necessidade_id IS NOT NULL;

COMMIT;
