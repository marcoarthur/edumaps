-- Revert edumaps:monitoramento_dados_abertos from pg

BEGIN;

  DROP TABLE analytics.datasets_monitorados;
  DROP TABLE analytics.monitoramento_execucoes;
  DROP TABLE analytics.monitoramento_estado;

COMMIT;
