-- Deploy edumaps:manutencao_escola to pg
-- requires: inventario_escolar
-- requires: planos_gestao
-- requires: pdde_prestacao_contas
--
-- #718 (épico #712): o plano de manutenção da escola. As necessidades vêm
-- do Censo (a lista curada manutencao-v1), do inventário (bem com
-- conservação ruim ou inservível) e do gestor. O custo é informado pelo
-- gestor (nulo = sem custo informado, nunca R$ 0). Uma necessidade vira
-- ação do plano de gestão e acompanha a situação dela.

BEGIN;

ALTER TABLE clean.inventario_itens
  ADD COLUMN conservacao TEXT CHECK (conservacao IS NULL OR conservacao IN ('bom', 'regular', 'ruim', 'inservivel'));
COMMENT ON COLUMN clean.inventario_itens.conservacao IS
'#718: a conservação do bem (bom, regular, ruim, inservivel). Ruim e inservível viram necessidade no plano de manutenção. O estado livre continua como observação.';

CREATE TABLE clean.manutencao_necessidades (
  id               BIGSERIAL   PRIMARY KEY,
  cod_inep         BIGINT      NOT NULL,
  origem           TEXT        NOT NULL CHECK (origem IN ('censo', 'inventario', 'gestor')),
  chave            TEXT        NOT NULL,
  descricao        TEXT        NOT NULL CHECK (length(btrim(descricao)) BETWEEN 1 AND 300),
  categoria        TEXT        NOT NULL CHECK (categoria IN ('essencial', 'desejavel')),
  custo_estimado   NUMERIC     CHECK (custo_estimado IS NULL OR custo_estimado >= 0),
  fonte_recurso    TEXT        CHECK (fonte_recurso IS NULL OR fonte_recurso IN ('pdde', 'fundeb', 'proprio', 'parceria', 'outro')),
  situacao         TEXT        NOT NULL DEFAULT 'aberta' CHECK (situacao IN ('aberta', 'no_plano', 'resolvida', 'descartada')),
  resolvida_por    TEXT        CHECK (resolvida_por IS NULL OR resolvida_por IN ('censo', 'inventario', 'acao')),
  motivo_descarte  TEXT        CHECK (motivo_descarte IS NULL OR length(btrim(motivo_descarte)) BETWEEN 1 AND 300),
  acao_id          BIGINT      REFERENCES clean.planos_acoes (id) ON DELETE SET NULL,
  versao           TEXT,
  gestor_id        BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  criado_em        TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em    TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT manutencao_necessidades_un UNIQUE (cod_inep, origem, chave),
  CONSTRAINT manutencao_descarte_ck CHECK ((situacao = 'descartada') = (motivo_descarte IS NOT NULL))
);
CREATE INDEX ix_manutencao_necessidades_inep ON clean.manutencao_necessidades (cod_inep, situacao);
COMMENT ON TABLE clean.manutencao_necessidades IS
'#718: as necessidades de manutenção da escola (Censo pela lista curada manutencao-v1, inventário com conservação ruim, ou informadas pelo gestor), com custo e fonte informados pelo gestor e a ligação com a ação do plano. Interna (sem GRANT ao leitor).';

COMMIT;
