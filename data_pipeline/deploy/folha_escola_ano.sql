-- Deploy edumaps:folha_escola_ano to pg
-- requires: folha_agregada
--
-- #963: a base de análise por escola (bloco "remuneracao") agregava a folha
-- do SIOPE do ano inteiro, no país, a cada pedido (EduMaps::BaseAnalise,
-- $SQL_FOLHA). No LXC, com 32,5 milhões de linhas, o CSV de uma UF passava
-- de 10 minutos. Esta tabela guarda o agregado por escola e ano, com a mesma
-- conta do $SQL_FOLHA; a base só junta com as escolas do recorte.
--
-- Tabela preenchida aos pedaços, não MV: a MV ordenava a folha inteira de
-- uma vez e encheu o disco do banco do LXC (8 GB livres; "No space left on
-- device" no primeiro deploy). Quase toda a folha é de um ano só, então os
-- pedaços são por ano E pelo prefixo do INEP (os 2 primeiros dígitos, a UF
-- da escola): cada escola cai num pedaço só, e o espaço temporário de um
-- pedaço é liberado antes do seguinte.
--
-- A contagem abaixo do piso depende do piso do ano, que fica no código
-- (%PISO_MAGISTERIO). Por isso a tabela guarda, por escola, a mediana do
-- salário base para 40 h de cada profissional do magistério com 3 meses ou
-- mais (sem dezembro) num array, sem CPF nem nome; a base conta as abaixo.
--
-- O mês incompleto do município (#557, #561) segue a mesma regra do
-- $SQL_MESES (a moda das categorias e metade da mediana dos registros do
-- ano), lida da analytics.mv_folha_mes_municipio, que é atualizada antes.

BEGIN;

CREATE TABLE analytics.folha_escola_ano (
  ano                 integer NOT NULL,
  cod_inep            bigint  NOT NULL,
  prof_magisterio     integer,
  prof_magisterio_mes float8,
  aux_educacional     integer,
  aux_educacional_mes float8,
  salario_aux         float8,
  salario_medio       float8,
  carga_media         float8,
  salario_40h         float8,
  gasto_ano           float8,
  gasto_fundeb_70     float8,
  gasto_fundeb_30     float8,
  gasto_outras        float8,
  meses               integer,
  meses_completos     integer,
  gasto_completos     float8,
  salario_base_40h    float8,
  mds_base_40h        float8[] NOT NULL DEFAULT '{}',
  PRIMARY KEY (ano, cod_inep)
);

COMMENT ON TABLE analytics.folha_escola_ano IS
'A folha do SIOPE por escola (cod_inep) e ano, com as colunas do bloco "remuneracao" da base de análise (#491, #561, #563, #575), sem a Secretaria (99999999). mds_base_40h: as medianas do salário base para 40 h dos profissionais do magistério com 3 meses ou mais (sem dezembro), sem CPF nem nome, para contar os abaixo do piso do ano. A base de análise lê daqui (#963). Preenchida por analytics.refresh_folha_escola_ano(), chamada pela analytics.refresh_salario_rede().';

-- Um pedaço: o ano e o prefixo do INEP (a UF da escola).
CREATE FUNCTION analytics.refresh_folha_escola_ano_pedaco(p_ano integer, p_pref integer) RETURNS void
LANGUAGE plpgsql
AS $f$
BEGIN
  DELETE FROM analytics.folha_escola_ano
   WHERE ano = p_ano AND cod_inep BETWEEN p_pref * 1000000 AND p_pref * 1000000 + 999999;
  INSERT INTO analytics.folha_escola_ano
    WITH a AS (
      SELECT cod6, ano,
             percentile_cont(0.5) WITHIN GROUP (ORDER BY registros) AS registros_habitual,
             mode() WITHIN GROUP (ORDER BY categorias) AS categorias_habitual
        FROM analytics.mv_folha_mes_municipio WHERE ano = p_ano GROUP BY 1, 2
    ), inc AS (
      SELECT m.cod6, m.ano, m.mes
        FROM analytics.mv_folha_mes_municipio m JOIN a USING (cod6, ano)
       WHERE m.mes IS NOT NULL
         AND (m.categorias < a.categorias_habitual OR m.registros < 0.5 * a.registros_habitual)
    ), pm AS (
      SELECT r.ano, r.cod_inep, left(r.mes, 3) AS m, r.cpf, r.nome_profissional, r.tipo,
             r.categoria = 'Auxiliar/Assistente Educacional' AS aux,
             sum(r.salario_total) AS s, sum(r.carga_horaria) AS ch,
             sum(r.salario_fundeb_max) AS f70, sum(r.salario_fundeb_min) AS f30,
             sum(r.salario_outros) AS fo, sum(r.salario_base) AS b,
             bool_or(i.mes IS NOT NULL) AS inc
        FROM clean.remuneracao_municipal r
        LEFT JOIN inc i
          ON i.cod6 = r.cod_municipio::text AND i.ano = r.ano
         AND i.mes = CASE left(r.mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
                       WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
                       WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END
       WHERE r.ano = p_ano AND r.cod_inep BETWEEN p_pref * 1000000 AND p_pref * 1000000 + 999999
         AND r.cod_inep <> 99999999
       GROUP BY 1, 2, 3, 4, 5, 6, 7
    ), md AS (
      SELECT ano, cod_inep, array_agg(md ORDER BY md) AS mds
        FROM (SELECT ano, cod_inep, cpf, nome_profissional,
                     percentile_cont(0.5) WITHIN GROUP (ORDER BY b / ch * 40) AS md
                FROM pm
               WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez' AND ch > 0 AND b IS NOT NULL
               GROUP BY 1, 2, 3, 4
              HAVING count(*) >= 3) x
       GROUP BY 1, 2
    )
    SELECT pm.ano, pm.cod_inep,
           (count(DISTINCT (cpf, nome_profissional)) FILTER (WHERE tipo = 'Profissionais do magistério'))::int AS prof_magisterio,
           round((count(*) FILTER (WHERE tipo = 'Profissionais do magistério'))::numeric / count(DISTINCT m), 1)::float8 AS prof_magisterio_mes,
           (count(DISTINCT (cpf, nome_profissional)) FILTER (WHERE aux))::int AS aux_educacional,
           round((count(*) FILTER (WHERE aux))::numeric / count(DISTINCT m), 1)::float8 AS aux_educacional_mes,
           round(avg(s) FILTER (WHERE aux AND m <> 'Dez'))::float8 AS salario_aux,
           round(avg(s) FILTER (WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez'))::float8 AS salario_medio,
           round((avg(ch) FILTER (WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez'))::numeric, 1)::float8 AS carga_media,
           round(avg(s / ch * 40) FILTER (WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez' AND ch > 0))::float8 AS salario_40h,
           round(sum(s))::float8 AS gasto_ano,
           round(sum(f70))::float8 AS gasto_fundeb_70,
           round(sum(f30))::float8 AS gasto_fundeb_30,
           round(sum(fo))::float8 AS gasto_outras,
           count(DISTINCT m)::int AS meses,
           (count(DISTINCT m) FILTER (WHERE NOT inc))::int AS meses_completos,
           coalesce(round(sum(s) FILTER (WHERE NOT inc)), 0)::float8 AS gasto_completos,
           round(avg(b / ch * 40) FILTER (WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez' AND ch > 0))::float8 AS salario_base_40h,
           coalesce(max(md.mds), '{}'::float8[]) AS mds_base_40h
      FROM pm LEFT JOIN md ON md.ano = pm.ano AND md.cod_inep = pm.cod_inep
     GROUP BY pm.ano, pm.cod_inep
  ;
END;
$f$;

-- Todos os pedaços (ou só os de um ano), e tira os anos que saíram da folha.
CREATE FUNCTION analytics.refresh_folha_escola_ano(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $f$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT DISTINCT ano, (cod_inep / 1000000)::int AS pref
             FROM analytics.mv_folha_mes
            WHERE p_ano IS NULL OR ano = p_ano
            ORDER BY 1, 2
  LOOP
    PERFORM analytics.refresh_folha_escola_ano_pedaco(r.ano, r.pref);
  END LOOP;
  -- o que não tem mais folha (ano ou prefixo que sumiu da carga)
  DELETE FROM analytics.folha_escola_ano f
   WHERE (p_ano IS NULL OR f.ano = p_ano)
     AND NOT EXISTS (SELECT 1 FROM analytics.mv_folha_mes m
                      WHERE m.ano = f.ano AND m.cod_inep / 1000000 = f.cod_inep / 1000000);
END;
$f$;

COMMENT ON FUNCTION analytics.refresh_folha_escola_ano(integer) IS
'#963: recalcula a analytics.folha_escola_ano aos pedaços (ano e prefixo do INEP), para não ordenar a folha inteira de uma vez. Depende da analytics.mv_folha_mes e da mv_folha_mes_municipio atualizadas.';

SELECT analytics.refresh_folha_escola_ano();

CREATE OR REPLACE FUNCTION analytics.refresh_salario_rede() RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede_md;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes;            -- #947
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes_municipio;  -- #947
  PERFORM analytics.refresh_folha_escola_ano();                             -- #963 (depois das de cima)
END;
$$;

COMMENT ON FUNCTION analytics.refresh_salario_rede() IS
'Recalcula, sem bloquear a leitura, as MVs da folha do SIOPE: o salário da rede (#595), a folha agregada por mês (#947) e por escola e ano (#963, tabela aos pedaços). Chamada no fim de cada carga da folha do SIOPE.';

COMMIT;
