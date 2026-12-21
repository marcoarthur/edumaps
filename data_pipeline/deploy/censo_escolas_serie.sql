-- Deploy edumaps:censo_escolas_serie to pg
-- requires: censo_matriculas_serie

BEGIN;

-- #1030 (OP-04): a conferência do Censo compara a escola de uma edição com a
-- anterior. clean.censo_escolas e clean.censo_docentes têm só a edição
-- corrente; esta série guarda, por escola e edição, as colunas que a
-- conferência mostra: a infraestrutura, as salas, os computadores para
-- alunos, os docentes e as turmas. Mesma forma da censo_matriculas_serie
-- (#773). As edições anteriores entram pela carga CensoEscolasSerie
-- (microdados do INEP); a corrente vem copiada. As turmas da edição
-- corrente não estão na base (decisão de 21/12: ficam nulas até a carga de
-- uma edição que as tenha).
CREATE TABLE clean.censo_escolas_serie (
    nu_ano_censo                   SMALLINT NOT NULL,
    co_entidade                    BIGINT   NOT NULL,
    tp_situacao_funcionamento      SMALLINT,
    in_agua_potavel                SMALLINT,
    in_energia_inexistente         SMALLINT,
    in_esgoto_inexistente          SMALLINT,
    in_banheiro                    SMALLINT,
    in_banheiro_pne                SMALLINT,
    in_cozinha                     SMALLINT,
    in_alimentacao                 SMALLINT,
    in_biblioteca                  SMALLINT,
    in_sala_leitura                SMALLINT,
    in_biblioteca_sala_leitura     SMALLINT,
    in_laboratorio_ciencias        SMALLINT,
    in_laboratorio_informatica     SMALLINT,
    in_quadra_esportes             SMALLINT,
    in_refeitorio                  SMALLINT,
    in_patio_coberto               SMALLINT,
    in_internet                    SMALLINT,
    in_internet_alunos             SMALLINT,
    in_banda_larga                 SMALLINT,
    in_acessibilidade_inexistente  SMALLINT,
    in_acessibilidade_rampas       SMALLINT,
    qt_salas_utilizadas            INTEGER,
    qt_desktop_aluno               INTEGER,
    qt_comp_portatil_aluno         INTEGER,
    qt_doc_bas                     INTEGER,
    qt_tur_bas                     INTEGER,
    qt_tur_inf                     INTEGER,
    qt_tur_fund                    INTEGER,
    qt_tur_med                     INTEGER,
    qt_tur_eja                     INTEGER,
    PRIMARY KEY (nu_ano_censo, co_entidade)
);
CREATE INDEX idx_censo_escolas_serie_entidade ON clean.censo_escolas_serie (co_entidade);
COMMENT ON TABLE clean.censo_escolas_serie IS
'#1030: infraestrutura, salas, computadores, docentes e turmas por escola e edição do Censo Escolar (INEP). Série da conferência do Censo; a edição corrente completa fica em clean.censo_escolas e clean.censo_docentes.';

INSERT INTO clean.censo_escolas_serie
SELECT e.nu_ano_censo, e.co_entidade, e.tp_situacao_funcionamento, e.in_agua_potavel, e.in_energia_inexistente, e.in_esgoto_inexistente, e.in_banheiro, e.in_banheiro_pne, e.in_cozinha, e.in_alimentacao, e.in_biblioteca, e.in_sala_leitura, e.in_biblioteca_sala_leitura, e.in_laboratorio_ciencias, e.in_laboratorio_informatica, e.in_quadra_esportes, e.in_refeitorio, e.in_patio_coberto, e.in_internet, e.in_internet_alunos, e.in_banda_larga, e.in_acessibilidade_inexistente, e.in_acessibilidade_rampas, e.qt_salas_utilizadas, e.qt_desktop_aluno, e.qt_comp_portatil_aluno,
       d.qt_doc_bas, NULL, NULL, NULL, NULL, NULL
  FROM clean.censo_escolas e
  LEFT JOIN clean.censo_docentes d
         ON d.co_entidade = e.co_entidade AND d.nu_ano_censo = e.nu_ano_censo;

-- dado público (Censo Escolar): leitura para o Assistente e os relatórios
GRANT SELECT ON clean.censo_escolas_serie TO edumaps_leitor;

COMMIT;
