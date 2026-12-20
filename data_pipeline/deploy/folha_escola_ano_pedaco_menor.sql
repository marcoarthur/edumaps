-- Deploy edumaps:folha_escola_ano_pedaco_menor to pg
-- requires: remuneracao_rotulos
--
-- #1026: a analytics.folha_escola_ano era recalculada em pedaços de ano e
-- prefixo de 2 dígitos do INEP (a UF). Com os rótulos da folha de 2025
-- consertados, o magistério de SP inteiro cai num pedaço só, e a mediana por
-- pessoa passou de 2,5 GB de arquivos temporários no LXC (8 GB livres no
-- disco). Em 3 dígitos, o maior pedaço (352, 1,67 mi de registros) ainda
-- passava. Os pedaços passam a ser de 4 dígitos do INEP (o maior, 375 mil).
-- E a lista das medianas por pessoa (mds_base_40h) passa a ser juntada
-- depois da agregação: era ela, copiada a cada linha, que estourava o
-- temporário no código 99999998. As contas são as mesmas.

BEGIN;

CREATE OR REPLACE FUNCTION analytics.refresh_folha_escola_ano_pedaco(p_ano integer, p_pref integer) RETURNS void
LANGUAGE plpgsql
AS $f$
BEGIN
  DELETE FROM analytics.folha_escola_ano
   WHERE ano = p_ano AND cod_inep BETWEEN p_pref * 10000 AND p_pref * 10000 + 9999;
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
       WHERE r.ano = p_ano AND r.cod_inep BETWEEN p_pref * 10000 AND p_pref * 10000 + 9999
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
    ), agg AS (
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
           round(avg(b / ch * 40) FILTER (WHERE tipo = 'Profissionais do magistério' AND m <> 'Dez' AND ch > 0))::float8 AS salario_base_40h
        FROM pm
       GROUP BY pm.ano, pm.cod_inep
    )
    -- As medianas entram depois de agregar, uma vez por escola: juntadas a
    -- cada linha de pm, a lista do código 99999998 (32 mil pessoas de 638
    -- municípios) era copiada em 234 mil linhas e ordenada (dezenas de GB).
    SELECT agg.*, coalesce(md.mds, '{}'::float8[]) AS mds_base_40h
      FROM agg LEFT JOIN md ON md.ano = agg.ano AND md.cod_inep = agg.cod_inep
  ;
END;
$f$;

-- Todos os pedaços (ou só os de um ano), e tira os anos que saíram da folha.
CREATE OR REPLACE FUNCTION analytics.refresh_folha_escola_ano(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $f$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT DISTINCT ano, (cod_inep / 10000)::int AS pref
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
                      WHERE m.ano = f.ano AND m.cod_inep / 10000 = f.cod_inep / 10000);
END;
$f$;

COMMENT ON FUNCTION analytics.refresh_folha_escola_ano(integer) IS
'#963, #1026: recalcula a analytics.folha_escola_ano aos pedaços (ano e prefixo de 4 dígitos do INEP), para não ordenar a folha inteira de uma vez. Depende da analytics.mv_folha_mes e da mv_folha_mes_municipio atualizadas.';

COMMIT;
