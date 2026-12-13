-- Deploy edumaps:monitoramento_dados_abertos to pg
-- requires: ideb_indicador_rendimento
--
-- #885: o job diário que monitora o dados.gov.br e classifica os conjuntos
-- novos ou atualizados (metadados públicos do portal; nada é ingerido).

BEGIN;

  CREATE TABLE analytics.monitoramento_estado (
    fonte               TEXT PRIMARY KEY,
    ultima_execucao_ok  TIMESTAMPTZ,
    ultima_tentativa    TIMESTAMPTZ,
    ultimo_erro         TEXT,
    atualizado_em       TIMESTAMPTZ NOT NULL DEFAULT now()
  );
  COMMENT ON TABLE analytics.monitoramento_estado IS
  '#885: o estado do monitoramento de cada portal. ultima_execucao_ok só avança numa execução sem erro; a seguinte coleta desde ela.';

  CREATE TABLE analytics.monitoramento_execucoes (
    id            BIGSERIAL PRIMARY KEY,
    fonte         TEXT NOT NULL,
    iniciado_em   TIMESTAMPTZ NOT NULL DEFAULT now(),
    terminado_em  TIMESTAMPTZ,
    desde         TIMESTAMPTZ,
    status        TEXT NOT NULL CHECK (status IN ('executando', 'ok', 'erro', 'sem_chave')),
    novos         INTEGER NOT NULL DEFAULT 0,
    atualizados   INTEGER NOT NULL DEFAULT 0,
    avaliar       INTEGER NOT NULL DEFAULT 0,
    consultas     INTEGER NOT NULL DEFAULT 0,
    erro          TEXT,
    relatorio     JSONB
  );
  CREATE INDEX monitoramento_execucoes_fonte_idx ON analytics.monitoramento_execucoes (fonte, iniciado_em DESC);
  COMMENT ON TABLE analytics.monitoramento_execucoes IS
  '#885: cada execução do monitoramento, com o relatório JSON do dia (execution_date, contagens e itens).';

  CREATE TABLE analytics.datasets_monitorados (
    id                 BIGSERIAL PRIMARY KEY,
    fonte              TEXT NOT NULL,
    dataset_id         TEXT NOT NULL,
    versao             TEXT NOT NULL,
    nome               TEXT,
    titulo             TEXT NOT NULL,
    organizacao        TEXT,
    url                TEXT,
    ultima_alteracao   TIMESTAMPTZ,
    ultima_atualizacao_dados TIMESTAMPTZ,
    novo               BOOLEAN NOT NULL,
    score              INTEGER NOT NULL CHECK (score BETWEEN 0 AND 100),
    categoria          TEXT NOT NULL CHECK (categoria IN ('indicador_qualidade', 'financiamento', 'infraestrutura',
                                                         'territorio_populacao', 'gestao_escolar', 'outro')),
    motivo             TEXT NOT NULL,
    acao               TEXT NOT NULL CHECK (acao IN ('avaliar_inclusao', 'monitorar', 'ignorar')),
    execucao_id        BIGINT REFERENCES analytics.monitoramento_execucoes (id) ON DELETE SET NULL,
    registrado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (fonte, dataset_id, versao)
  );
  CREATE INDEX datasets_monitorados_acao_idx ON analytics.datasets_monitorados (acao, registrado_em DESC);
  COMMENT ON TABLE analytics.datasets_monitorados IS
  '#885: o histórico dos conjuntos classificados. Uma linha por (conjunto, versão dos metadados): a mesma versão não se repete.';

COMMIT;
