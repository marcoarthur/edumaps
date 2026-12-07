-- Deploy edumaps:censo_matriculas_serie_rede to pg
-- requires: censo_matriculas_serie

BEGIN;

-- #789 (DT-02): a rede (TP_DEPENDENCIA) e o município de cada escola EM CADA
-- edição, para a série das outras redes do município e da rede da escola. A
-- rede de 2025 não serve para 2023: a escola que fechou antes de 2025 não
-- está em clean.censo_escolas, e a que mudou de rede contaria na errada.
-- A edição corrente vem de clean.censo_escolas; as anteriores, da recarga
-- CensoMatriculasSerie (que passa a ler as duas colunas). Até a recarga,
-- ficam nulas e a tela não mostra a série por rede daquela edição.
ALTER TABLE clean.censo_matriculas_serie
  ADD COLUMN tp_dependencia SMALLINT,
  ADD COLUMN co_municipio   INTEGER;

UPDATE clean.censo_matriculas_serie s
   SET tp_dependencia = c.tp_dependencia, co_municipio = c.co_municipio
  FROM clean.censo_escolas c
 WHERE c.co_entidade = s.co_entidade AND c.nu_ano_censo = s.nu_ano_censo;

CREATE INDEX idx_censo_matriculas_serie_municipio ON clean.censo_matriculas_serie (co_municipio, nu_ano_censo);

COMMENT ON COLUMN clean.censo_matriculas_serie.tp_dependencia IS
'#789: a rede da escola NAQUELA edição (1 federal, 2 estadual, 3 municipal, 4 privada); nula até a carga da edição ler a coluna.';
COMMENT ON COLUMN clean.censo_matriculas_serie.co_municipio IS
'#789: o município da escola NAQUELA edição (IBGE, 7 dígitos).';

COMMIT;
