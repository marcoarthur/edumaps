-- Deploy edumaps:censo_matriculas_serie to pg
-- requires: matriculas_censo_2025

BEGIN;

-- #773 (DR-04): a série das matrículas por escola, uma linha por edição do
-- Censo Escolar, só com as colunas principais (o detalhamento dos
-- itinerários do médio só existe no layout de 2025). Tabela PRÓPRIA:
-- clean.censo_matriculas continua com uma edição só, e as consultas que
-- supõem isso (410 lugares) não mudam. As edições anteriores entram pela
-- carga CensoMatriculasSerie (microdados do INEP); a de 2025 vem copiada.
CREATE TABLE clean.censo_matriculas_serie (
    nu_ano_censo   SMALLINT NOT NULL,
    co_entidade    BIGINT   NOT NULL,
    qt_mat_bas     INTEGER,
    qt_mat_inf     INTEGER,
    qt_mat_inf_cre INTEGER,
    qt_mat_inf_pre INTEGER,
    qt_mat_fund    INTEGER,
    qt_mat_fund_ai INTEGER,
    qt_mat_fund_af INTEGER,
    qt_mat_med     INTEGER,
    qt_mat_prof    INTEGER,
    qt_mat_eja     INTEGER,
    qt_mat_esp     INTEGER,
    PRIMARY KEY (nu_ano_censo, co_entidade)
);
CREATE INDEX idx_censo_matriculas_serie_entidade ON clean.censo_matriculas_serie (co_entidade);
COMMENT ON TABLE clean.censo_matriculas_serie IS
'#773: matrículas por escola e edição do Censo Escolar (INEP), colunas principais. Série para a evolução das matrículas; a edição corrente completa fica em clean.censo_matriculas.';

INSERT INTO clean.censo_matriculas_serie
SELECT nu_ano_censo, co_entidade, qt_mat_bas, qt_mat_inf, qt_mat_inf_cre, qt_mat_inf_pre, qt_mat_fund,
       qt_mat_fund_ai, qt_mat_fund_af, qt_mat_med, qt_mat_prof, qt_mat_eja, qt_mat_esp
  FROM clean.censo_matriculas;

-- dado público (Censo Escolar): leitura para o Assistente e os relatórios
GRANT SELECT ON clean.censo_matriculas_serie TO edumaps_leitor;

COMMIT;
