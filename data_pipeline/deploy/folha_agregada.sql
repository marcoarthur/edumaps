-- Deploy edumaps:folha_agregada to pg
-- requires: analytics_salario_rede_situacao
--
-- #947 (rodada LX, LX-01 e LX-02): no produto, a clean.remuneracao_municipal
-- tem 32,5 milhões de linhas, e as telas que a agregavam a cada pedido
-- (/fontes, comparar as redes da UF, a cobertura e o dicionário da base de
-- análise) não abriam. A folha passa a ser agregada uma vez, no fim da carga
-- do SIOPE, em duas MVs, e as telas leem delas:
--   analytics.mv_folha_mes            município, ano, mês e escola: as somas
--   analytics.mv_folha_mes_municipio  município, ano e mês: registros e
--                                     categorias (não se somam por escola)
-- A analytics.refresh_salario_rede(), que a carga e os testes já chamam,
-- passa a atualizar as duas.

BEGIN;

CREATE MATERIALIZED VIEW analytics.mv_folha_mes AS
SELECT cod6, ano, m3,
       CASE m3 WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
               WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS mes,
       cod_inep, escola, registros, total, f70, f30, fo
  FROM (
    SELECT cod_municipio::text AS cod6, ano, left(mes, 3) AS m3, cod_inep,
           max(escola) AS escola, count(*)::int AS registros,
           sum(salario_total) AS total, sum(salario_fundeb_max) AS f70,
           sum(salario_fundeb_min) AS f30, sum(salario_outros) AS fo
      FROM clean.remuneracao_municipal
     WHERE cod_municipio IS NOT NULL AND ano IS NOT NULL AND mes IS NOT NULL AND cod_inep IS NOT NULL
     GROUP BY 1, 2, 3, 4
  ) x
WITH NO DATA;

CREATE UNIQUE INDEX mv_folha_mes_pk ON analytics.mv_folha_mes (cod6, ano, m3, cod_inep);
CREATE INDEX mv_folha_mes_ano ON analytics.mv_folha_mes (ano);

COMMENT ON MATERIALIZED VIEW analytics.mv_folha_mes IS
'A folha do SIOPE agregada por município (cod6), ano, mês (m3: as três primeiras letras; mes: 1 a 12) e escola (cod_inep; 99999999 = a Secretaria): registros e as somas do salário total e por fonte (f70, f30, fo). Sem CPF nem nome. As telas que agregam a folha leem daqui (#947). Atualizada por analytics.refresh_salario_rede(). Linhas da folha com município, ano, mês ou escola vazios ficam de fora.';

CREATE MATERIALIZED VIEW analytics.mv_folha_mes_municipio AS
SELECT cod_municipio::text AS cod6, ano, left(mes, 3) AS m3,
       CASE left(mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
               WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS mes,
       count(*)::int AS registros, count(DISTINCT categoria)::int AS categorias
  FROM clean.remuneracao_municipal
 WHERE cod_municipio IS NOT NULL AND ano IS NOT NULL AND mes IS NOT NULL
 GROUP BY 1, 2, 3
WITH NO DATA;

CREATE UNIQUE INDEX mv_folha_mes_municipio_pk ON analytics.mv_folha_mes_municipio (cod6, ano, m3);

COMMENT ON MATERIALIZED VIEW analytics.mv_folha_mes_municipio IS
'A folha do SIOPE por município (cod6), ano e mês: registros e categorias distintas, para achar o mês com a folha pela metade (#557). Separada da analytics.mv_folha_mes porque as categorias não se somam por escola (#947). Atualizada por analytics.refresh_salario_rede().';

REFRESH MATERIALIZED VIEW analytics.mv_folha_mes;
REFRESH MATERIALIZED VIEW analytics.mv_folha_mes_municipio;

CREATE OR REPLACE FUNCTION analytics.refresh_salario_rede() RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede_md;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes;            -- #947
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes_municipio;  -- #947
END;
$$;

COMMENT ON FUNCTION analytics.refresh_salario_rede() IS
'Recalcula, sem bloquear a leitura, as MVs da folha do SIOPE: o salário da rede (#595) e a folha agregada por mês (#947). Chamada no fim de cada carga da folha do SIOPE.';

COMMIT;
