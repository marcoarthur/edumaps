-- Deploy edumaps:pdde_calendario to pg
-- requires: pdde_uex_escola
--
-- #715 (épico #712): o calendário usual do PDDE, medido nos próprios dados.
-- Para cada ano, o mês em que metade das UEx do país recebeu a primeira
-- parcela positiva do ano (mediana) e o mês em que três quartos a receberam
-- (p75). A primeira parcela de uma escola depois do p75 é "depois do
-- calendário usual". Refeito pelo job ligar_uex_escola.

BEGIN;

CREATE TABLE analytics.pdde_calendario (
  ano          INTEGER     PRIMARY KEY,
  mes_mediano  INTEGER     NOT NULL CHECK (mes_mediano BETWEEN 1 AND 12),
  mes_p75      INTEGER     NOT NULL CHECK (mes_p75 BETWEEN 1 AND 12),
  n_uex        INTEGER     NOT NULL,
  versao       TEXT        NOT NULL,
  calculado_em TIMESTAMPTZ NOT NULL DEFAULT now()
);
COMMENT ON TABLE analytics.pdde_calendario IS
'#715: o calendário usual do PDDE por ano, medido em clean.pdde_uex: o mês da primeira parcela positiva do ano de cada UEx, mediana e p75 entre as UEx do país.';

COMMIT;
