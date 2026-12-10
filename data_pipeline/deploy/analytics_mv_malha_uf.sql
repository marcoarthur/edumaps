-- Deploy edumaps:analytics_mv_malha_uf to pg
-- requires: malha_municipio
-- requires: raw_municipios_sp
-- requires: analytics_views_materializadas
--
-- #825 (GE-01): os municípios de cada UF prontos para o mapa coroplético da
-- UF: a geometria simplificada em GeoJSON e a região geográfica imediata e a
-- intermediária do IBGE (2017), que agrupam a concentração regional.
--
-- A simplificação é por município (ST_SimplifyPreserveTopology, 0,005°, cerca
-- de 500 m): SP vai de 2 milhões de pontos a 23 mil (460 kB de GeoJSON), o
-- país a 5,7 MB. As divisas de dois vizinhos simplificam cada uma por si e
-- deixam frestas menores que a tolerância; no mapa elas somem sob o contorno
-- branco dos municípios. A simplificação das divisas compartilhadas
-- (ST_CoverageSimplify) pede GEOS 3.12, e a reconstrução pelas arestas levou
-- mais de 7 minutos só para SP.
--
-- Estática: só muda com a malha. Não entra no refresh_views_ingestao().
BEGIN;

CREATE MATERIALIZED VIEW analytics.mv_malha_uf AS
SELECT m.codigo_ibge,
       m.nome_municipio                AS municipio,
       m.sigla_uf,
       r.codigo_regiao_imediata       AS cd_rgi,
       r.nome_regiao_imediata         AS nm_rgi,
       r.codigo_regiao_intermediaria  AS cd_rgint,
       r.nome_regiao_intermediaria    AS nm_rgint,
       ST_AsGeoJSON(ST_SimplifyPreserveTopology(m.geometry, 0.005), 3) AS geojson
  FROM clean.malha_municipio m
  LEFT JOIN clean.municipios_sp r ON r.codigo_ibge = m.codigo_ibge
 WHERE m.geometry IS NOT NULL;

CREATE UNIQUE INDEX ux_mv_malha_uf_codigo ON analytics.mv_malha_uf (codigo_ibge);
CREATE INDEX ix_mv_malha_uf_uf ON analytics.mv_malha_uf (sigla_uf);

COMMENT ON MATERIALIZED VIEW analytics.mv_malha_uf IS
  '#825: os municípios de cada UF para o mapa da UF: a geometria simplificada (0,005°, por município) em GeoJSON e as regiões imediata e intermediária do IBGE (2017).';

COMMIT;
