-- Deploy edumaps:clean_setor_divisao to pg
-- requires: malha_setor_censitario
-- requires: analytics_views_materializadas
--
-- #827 (GE-03): as divisões do IBGE dentro do município, para a camada de
-- áreas no mapa da rede. A malha de setores do Censo 2022 traz, em cada
-- setor, o distrito, o subdistrito e o bairro, com o nome. Cada município se
-- divide de um jeito: São Paulo em 96 distritos; Rio de Janeiro em 33
-- subdistritos e 162 bairros; Porto Alegre só em 94 bairros.
--
-- 1. clean.setor_divisao: os três níveis de cada setor. Carga: job
--    SetoresCenso2022 (com a malha, ou só ela com so=divisao).
-- 2. analytics.mv_divisao_municipio: a área de cada divisão, a união dos
--    setores dela (simplificada, 0,0005°, cerca de 50 m), só nos níveis com
--    2 áreas ou mais no município. O subdistrito entra só quando é mais fino
--    que o distrito (em São Paulo os dois coincidem). O bairro pode não
--    cobrir o município inteiro (setores sem bairro): n_setores e
--    setores_municipio dizem a cobertura.
--    Criada com dados (vazia antes da carga, mas legível).
--    Estática: muda só com a malha. Refrescada pelo loader, não pelo
--    refresh_views_ingestao().
BEGIN;

CREATE TABLE clean.setor_divisao (
  codigo_setor text PRIMARY KEY REFERENCES clean.malha_setor_censitario (codigo_setor) ON DELETE CASCADE,
  codigo_ibge  text NOT NULL,
  cd_dist      text,
  nm_dist      text,
  cd_subdist   text,
  nm_subdist   text,
  cd_bairro    text,
  nm_bairro    text
);
CREATE INDEX ix_setor_divisao_ibge ON clean.setor_divisao (codigo_ibge);

COMMENT ON TABLE clean.setor_divisao IS
  '#827: o distrito, o subdistrito e o bairro de cada setor censitário (código e nome), da malha de setores do Censo 2022 (IBGE, BR_setores_CD2022.gpkg). Loader: job SetoresCenso2022.';

-- dado público, sem dado pessoal
GRANT SELECT ON clean.setor_divisao TO edumaps_leitor;

CREATE MATERIALIZED VIEW analytics.mv_divisao_municipio AS
WITH d AS (
  SELECT d.*, m.geometry
    FROM clean.setor_divisao d
    JOIN clean.malha_setor_censitario m USING (codigo_setor)
),
conta AS (
  SELECT codigo_ibge, count(*) AS setores_municipio,
         count(DISTINCT cd_dist) AS n_dist, count(DISTINCT cd_subdist) AS n_subdist,
         count(DISTINCT cd_bairro) AS n_bairro
    FROM clean.setor_divisao
   GROUP BY codigo_ibge
),
areas AS (
  SELECT d.codigo_ibge, 'distrito'::text AS nivel, d.cd_dist AS codigo, min(d.nm_dist) AS nome,
         count(*) AS n_setores, ST_Union(d.geometry) AS g
    FROM d JOIN conta c USING (codigo_ibge)
   WHERE c.n_dist >= 2 AND d.cd_dist IS NOT NULL
   GROUP BY d.codigo_ibge, d.cd_dist
  UNION ALL
  SELECT d.codigo_ibge, 'subdistrito', d.cd_subdist, min(d.nm_subdist), count(*), ST_Union(d.geometry)
    FROM d JOIN conta c USING (codigo_ibge)
   WHERE c.n_subdist >= 2 AND c.n_subdist > c.n_dist AND d.cd_subdist IS NOT NULL
   GROUP BY d.codigo_ibge, d.cd_subdist
  UNION ALL
  SELECT d.codigo_ibge, 'bairro', d.cd_bairro, min(d.nm_bairro), count(*), ST_Union(d.geometry)
    FROM d JOIN conta c USING (codigo_ibge)
   WHERE c.n_bairro >= 2 AND d.cd_bairro IS NOT NULL
   GROUP BY d.codigo_ibge, d.cd_bairro
)
SELECT a.codigo_ibge, a.nivel, a.codigo, a.nome, a.n_setores::int AS n_setores,
       c.setores_municipio::int AS setores_municipio,
       ST_AsGeoJSON(ST_SimplifyPreserveTopology(a.g, 0.0005), 5) AS geojson
  FROM areas a JOIN conta c USING (codigo_ibge);

CREATE UNIQUE INDEX ux_mv_divisao_municipio ON analytics.mv_divisao_municipio (codigo_ibge, nivel, codigo);

COMMENT ON MATERIALIZED VIEW analytics.mv_divisao_municipio IS
  '#827: as áreas das divisões do IBGE (distrito, subdistrito, bairro) de cada município, a união dos setores simplificada (0,0005°) em GeoJSON, só nos níveis com 2 áreas ou mais. Refrescada pelo job SetoresCenso2022.';

COMMIT;
