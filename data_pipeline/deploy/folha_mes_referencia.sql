-- Deploy edumaps:folha_mes_referencia to pg
-- requires: folha_equipe
--
-- #1120 (rodada EQ, EQ-03): o mês de referência da folha de cada rede, por
-- ano, numa regra só para todas as telas da folha por pessoa (a equipe das
-- escolas, o indício de acúmulo). É o mês mais recente "completo": fora
-- janeiro (nas férias, os temporários ainda não foram contratados) e com a
-- maior parte das pessoas em escola (um mês que chegou só no total da
-- Secretaria, como Cuiabá de julho de 2026 em diante, está parcial). Sem mês
-- completo no ano, o mais recente (completo = false).

BEGIN;

CREATE VIEW analytics.folha_mes_ref AS
  WITH m AS (
    SELECT cod6, ano, mes,
           coalesce(sum(pessoas) FILTER (WHERE cod_inep <> 99999999), 0) AS em_escola,
           coalesce(sum(pessoas) FILTER (WHERE cod_inep = 99999999), 0) AS secretaria
      FROM analytics.folha_equipe_escola
     GROUP BY 1, 2, 3
  )
  SELECT DISTINCT ON (cod6, ano)
         cod6, ano, mes, (mes <> 1 AND em_escola >= secretaria) AS completo
    FROM m
   ORDER BY cod6, ano, (mes <> 1 AND em_escola >= secretaria) DESC, mes DESC;

COMMENT ON VIEW analytics.folha_mes_ref IS
'#1120: o mês de referência da folha de cada rede (cod6) no ano: o mais recente fora janeiro e com a maior parte das pessoas em escola; sem ele, o mais recente (completo = false).';

COMMIT;
