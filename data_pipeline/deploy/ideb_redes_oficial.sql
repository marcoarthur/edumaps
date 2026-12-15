-- Deploy edumaps:ideb_redes_oficial to pg
-- requires: ideb_esperado_indices
--
-- #915 (IB-01): o IDEB oficial da rede. O INEP divulga, por município, o
-- IDEB de cada rede (municipal, estadual, pública e federal), calculado com
-- os alunos dela. Até aqui o "IDEB da rede" das telas era a média simples
-- das escolas, que em 2025 fica a 0,3 ponto ou mais do oficial em 1.067
-- redes municipais (anos iniciais). Carregada pelo job INEPIdeb, de
-- divulgacao_<etapa>_municipios_<edição>.zip, com a série inteira.

BEGIN;

  CREATE TABLE clean.ideb_redes (
      codigo_ibge          INTEGER     NOT NULL,
      sg_uf                VARCHAR(2)  NOT NULL,
      no_municipio         VARCHAR(100),
      rede                 VARCHAR(10) NOT NULL CHECK (rede IN ('municipal', 'estadual', 'publica', 'federal')),
      etapa                VARCHAR(15) NOT NULL CHECK (etapa IN ('fundamental_i', 'fundamental_ii', 'ensino_medio')),
      ano                  INTEGER     NOT NULL,
      aprovacao_si_4       NUMERIC(8,4),
      aprovacao_1          NUMERIC(8,4),
      aprovacao_2          NUMERIC(8,4),
      aprovacao_3          NUMERIC(8,4),
      aprovacao_4          NUMERIC(8,4),
      indicador_rendimento NUMERIC(7,6) CHECK (indicador_rendimento IS NULL OR indicador_rendimento BETWEEN 0 AND 1),
      nota_matematica      NUMERIC(8,2),
      nota_portugues       NUMERIC(8,2),
      nota_media           NUMERIC(8,2),
      ideb_observado       NUMERIC(4,1),
      ideb_projecao        NUMERIC(4,1),
      PRIMARY KEY (codigo_ibge, rede, etapa, ano)
  );
  CREATE INDEX idx_ideb_redes_uf ON clean.ideb_redes (sg_uf, rede, etapa, ano);

  COMMENT ON TABLE clean.ideb_redes IS
  '#915: o IDEB oficial da rede, por município, rede (municipal, estadual, pública, federal), etapa e edição, como o INEP divulga (divulgacao_<etapa>_municipios_<edição>.zip). Carga pelo job INEPIdeb, com a série inteira da edição. É o "IDEB da rede" das telas; a média das escolas fica só onde o INEP não divulga. Pública: GRANT ao leitor.';
  COMMENT ON COLUMN clean.ideb_redes.rede IS
  'A rede como o INEP a divulga: municipal, estadual, publica (as duas e a federal juntas) ou federal.';
  COMMENT ON COLUMN clean.ideb_redes.ideb_observado IS
  'O IDEB da rede no município (N × P, com os alunos da rede), publicado pelo INEP. Não é a média das escolas.';

  GRANT SELECT ON clean.ideb_redes TO edumaps_leitor;

COMMIT;
