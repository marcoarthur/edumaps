-- Deploy edumaps:diretrizes_consultas to pg
-- requires: clean_normas_trecho_base
-- requires: planos_gestao
-- requires: gestor_reunioes
--
-- #840 (épico #837): o painel "O que as normas dizem" na ação do plano.
-- Cada consulta da escola fica registrada, com o resultado do método e a
-- decisão do gestor (DN-03, DN-11): confirmar a ação, ou seguir apesar da
-- vedação com o motivo, e a ata da reunião que mudou a ação. É a trilha que
-- o relatório da prestação de contas (#841) e a visão da rede (#842) leem.
--
-- Dado da escola (a descrição da ação): SEM GRANT ao edumaps_leitor.

BEGIN;

CREATE TABLE clean.diretrizes_consultas (
  id             bigserial   PRIMARY KEY,
  cod_inep       bigint      NOT NULL,
  gestor_id      bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  acao_texto     text        NOT NULL CHECK (length(btrim(acao_texto)) BETWEEN 1 AND 1000),
  destinacao     text        NOT NULL,
  exercicio      integer     NOT NULL CHECK (exercicio BETWEEN 2000 AND 2100),
  situacao       text        NOT NULL DEFAULT 'pendente' CHECK (situacao IN ('pendente', 'pronta', 'erro')),
  erro           text,
  -- o resultado do método (EduMaps::Model::Diretrizes::classificar)
  versao         text,
  estado         text        CHECK (estado IS NULL OR estado IN ('ha_base', 'ha_vedacao', 'nao_encontrei')),
  resultado      jsonb,
  -- a ação ligada (gravada depois de salvar a ação) e a decisão do gestor
  acao_id        bigint      REFERENCES clean.planos_acoes (id) ON DELETE SET NULL,
  decisao        text        CHECK (decisao IS NULL OR decisao IN ('confirmada', 'seguir_apesar')),
  motivo         text        CHECK (motivo IS NULL OR length(btrim(motivo)) BETWEEN 1 AND 300),
  reuniao_id     bigint      REFERENCES clean.reunioes (id) ON DELETE SET NULL,
  decidido_por   bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  decidido_em    timestamptz,
  criado_em      timestamptz NOT NULL DEFAULT now(),
  respondido_em  timestamptz,
  CONSTRAINT ck_diretrizes_pronta CHECK ((situacao = 'pronta') = (estado IS NOT NULL)),
  CONSTRAINT ck_diretrizes_decisao CHECK ((decisao IS NULL) = (decidido_em IS NULL)),
  -- seguir apesar da vedação exige o motivo (DN-03)
  CONSTRAINT ck_diretrizes_motivo CHECK (decisao IS DISTINCT FROM 'seguir_apesar' OR motivo IS NOT NULL)
);

CREATE INDEX idx_diretrizes_consultas_escola ON clean.diretrizes_consultas (cod_inep, criado_em DESC);
CREATE INDEX idx_diretrizes_consultas_acao ON clean.diretrizes_consultas (acao_id, criado_em DESC) WHERE acao_id IS NOT NULL;

COMMENT ON TABLE clean.diretrizes_consultas IS
  'O que as normas do PDDE dizem sobre a ação da escola (#840): a consulta (o texto, a destinação e o exercício), o resultado do método diretrizes-vN e a decisão do gestor. Dado da escola: sem GRANT ao edumaps_leitor.';
COMMENT ON COLUMN clean.diretrizes_consultas.resultado IS
  'A resposta de EduMaps::Model::Diretrizes::classificar: os trechos citados (norma, dispositivo, texto, url_oficial), a justificativa, a regra, o modo da busca e as normas consultadas.';
COMMENT ON COLUMN clean.diretrizes_consultas.decisao IS
  'confirmada | seguir_apesar (com o motivo, obrigatório). Nulo: o gestor ainda não decidiu.';

COMMIT;
