-- Deploy edumaps:analytics_mv_criancas_idade to pg
-- requires: sinasc_nascidos
-- requires: censo_matriculas_serie
-- requires: analytics_views_materializadas
--
-- #818 (DW-01): as crianças da idade da creche e da pré-escola por
-- município e edição do Censo, pela MESMA regra do painel
-- (EduMaps::Model::MatriculasSerie->nascidos, #801/#807), para o Assistente do
-- Censo ler pronto em vez de montar a coorte à mão:
--   * a coorte é a idade em 31 de março da edição: creche (0 a 3 anos) de
--     abril de Y-4 a março de Y; pré-escola (4 e 5) de abril de Y-6 a março
--     de Y-4;
--   * `completo` só com as 27 UFs carregadas em cada ano de nascimento (o
--     painel deixa o total nulo sem isso);
--   * `preliminar` se algum ano da coorte é dado preliminar do SINASC;
--   * `ja_nascida`: a edição vem depois da última do Censo (as crianças já
--     nasceram, a matrícula ainda não existe).
-- As edições vão de 2021 à última cuja coorte da pré pode estar completa.
-- Refrescada por analytics.refresh_views_ingestao() ao fim de cada carga.
BEGIN;

CREATE MATERIALIZED VIEW analytics.mv_criancas_idade AS
WITH cob AS (
    SELECT substring(arquivo from 5 for 4)::int AS ano,
           count(DISTINCT arquivo) >= 27        AS ok,
           bool_or(preliminar)                  AS prelim
      FROM clean.sinasc_nascidos GROUP BY 1
), et(etapa, ini, fim) AS (
    VALUES ('creche', 4, 0), ('pre_escola', 6, 4)
), ed AS (
    SELECT generate_series(2021, COALESCE((SELECT max(ano) FROM cob WHERE ok), 2020) + 4) AS edicao
), jan AS (
    SELECT e.edicao, t.etapa, t.ini, t.fim,
           bool_and(COALESCE(c.ok, false))      AS completo,
           bool_or(COALESCE(c.prelim, false))   AS preliminar
      FROM ed e CROSS JOIN et t
      CROSS JOIN LATERAL generate_series(e.edicao - t.ini, e.edicao - t.fim) AS a(ano)
      LEFT JOIN cob c ON c.ano = a.ano
     GROUP BY 1, 2, 3, 4
)
SELECT s.codigo_ibge,
       j.edicao::smallint                                AS edicao,
       j.etapa,
       make_date(j.edicao - j.ini, 4, 1)                 AS nascidos_de,
       make_date(j.edicao - j.fim, 3, 1)                 AS nascidos_ate,
       sum(s.nascidos)::int                              AS total,
       j.completo,
       j.preliminar,
       j.edicao > COALESCE((SELECT max(nu_ano_censo) FROM clean.censo_matriculas_serie), 0) AS ja_nascida
  FROM jan j
  JOIN clean.sinasc_nascidos s
    ON make_date(s.ano, s.mes, 1) BETWEEN make_date(j.edicao - j.ini, 4, 1) AND make_date(j.edicao - j.fim, 3, 1)
 GROUP BY s.codigo_ibge, j.edicao, j.etapa, j.ini, j.fim, j.completo, j.preliminar;

CREATE UNIQUE INDEX mv_criancas_idade_pk ON analytics.mv_criancas_idade (codigo_ibge, edicao, etapa);

COMMENT ON MATERIALIZED VIEW analytics.mv_criancas_idade IS
'#818: crianças da idade da creche (0 a 3 anos) e da pré-escola (4 e 5) por município (codigo_ibge, 7 dígitos) e edição do Censo, pelos nascidos vivos do SINASC (residência da mãe), na coorte de 31 de março. Use SÓ as linhas com completo = true. ja_nascida = edição depois da última do Censo (as crianças já nasceram). Nascido não é morador: é a ordem de grandeza da geração. Mesma regra do painel da rede.';
COMMENT ON COLUMN analytics.mv_criancas_idade.total IS 'Nascidos vivos da coorte (a geração da idade da etapa na edição)';
COMMENT ON COLUMN analytics.mv_criancas_idade.completo IS 'true só com as 27 UFs em cada ano de nascimento da coorte; sem isso o total é parcial e não deve ser usado';

GRANT SELECT ON analytics.mv_criancas_idade TO edumaps_leitor;

CREATE OR REPLACE FUNCTION analytics.refresh_views_ingestao() RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_mobilidade_escola;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_acessibilidade_saude;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_esforco_fiscal_educacao;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_criancas_idade;   -- #818
END $$;

COMMIT;
