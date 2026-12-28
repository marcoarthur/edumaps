-- Deploy edumaps:rede_escolas_ano_ideb_etapa to pg
-- #1091 (RT-02): a mv_rede_escolas passa a dizer a edição do IDEB de cada
-- etapa (ano_ideb_fund_i, ano_ideb_fund_ii, ano_ideb_medio). O ano_ideb
-- único é o maior entre as etapas, e o IDEB de uma etapa pode ser bem mais
-- antigo (a rede estadual de Taubaté nos anos iniciais: 2011). A definição
-- é a de ideb_oficial_rede_escolas, com as três colunas. Nada depende da MV.

BEGIN;

DROP MATERIALIZED VIEW analytics.mv_rede_escolas;

CREATE MATERIALIZED VIEW analytics.mv_rede_escolas AS
WITH
-- Base de municípios + rede (administração)
rede_base AS (
    SELECT DISTINCT
        co_municipio,
        tp_dependencia,
        no_municipio,
        sg_uf,
        no_regiao
    FROM clean.censo_escolas
    WHERE co_municipio IS NOT NULL AND tp_dependencia IS NOT NULL
      AND tp_situacao_funcionamento = 1      -- #479: só escolas em funcionamento
),

-- Agregados de escolas e matrículas (Censo Escolar 2025), só das escolas em
-- funcionamento (#479): as paralisadas e extintas não têm matrícula e
-- inflavam o total de escolas e baixavam os alunos por escola.
escolas_agregado AS (
    SELECT
        e.co_municipio,
        e.tp_dependencia,
        COUNT(DISTINCT e.co_entidade) AS total_escolas,
        SUM(COALESCE(e.nro_etapas, 0)) AS total_etapas,
        ROUND(AVG(COALESCE(e.nro_etapas, 0))::NUMERIC, 1) AS media_etapas,
        SUM(COALESCE(m.qt_mat_bas, 0)) AS total_matriculas,
        SUM(COALESCE(m.qt_mat_inf, 0)) AS matriculas_infantil,
        SUM(COALESCE(m.qt_mat_inf_cre, 0)) AS matriculas_creche,
        SUM(COALESCE(m.qt_mat_inf_pre, 0)) AS matriculas_pre,
        -- #518: privadas conveniadas com a prefeitura (sozinha ou com o estado).
        -- #545: no DF não há prefeitura; o convênio é com o governo distrital,
        -- que o Censo registra como esfera estadual (2).
        COUNT(DISTINCT e.co_entidade) FILTER (WHERE e.tp_dependencia = 4 AND e.in_poder_publico_parceria = 1 AND (e.tp_poder_publico_parceria IN (1, 3) OR (e.co_municipio::text = '5300108' AND e.tp_poder_publico_parceria = 2))) AS escolas_conveniadas,
        SUM(COALESCE(m.qt_mat_inf_cre, 0)) FILTER (WHERE e.tp_dependencia = 4 AND e.in_poder_publico_parceria = 1 AND (e.tp_poder_publico_parceria IN (1, 3) OR (e.co_municipio::text = '5300108' AND e.tp_poder_publico_parceria = 2))) AS matriculas_creche_conveniada,
        SUM(COALESCE(m.qt_mat_inf_pre, 0)) FILTER (WHERE e.tp_dependencia = 4 AND e.in_poder_publico_parceria = 1 AND (e.tp_poder_publico_parceria IN (1, 3) OR (e.co_municipio::text = '5300108' AND e.tp_poder_publico_parceria = 2))) AS matriculas_pre_conveniada,
        SUM(COALESCE(m.qt_mat_fund, 0)) AS matriculas_fundamental,
        SUM(COALESCE(m.qt_mat_fund_ai, 0)) AS matriculas_fundamental_ai,
        SUM(COALESCE(m.qt_mat_fund_af, 0)) AS matriculas_fundamental_af,
        SUM(COALESCE(m.qt_mat_med, 0)) AS matriculas_medio,
        SUM(COALESCE(m.qt_mat_prof, 0)) AS matriculas_profissional,
        SUM(COALESCE(m.qt_mat_eja, 0)) AS matriculas_eja,
        SUM(COALESCE(m.qt_mat_esp, 0)) AS matriculas_especial,
        SUM(COALESCE(m.qt_mat_bas_int, 0)) AS matriculas_integral,
        SUM(COALESCE(d.qt_doc_bas, 0)) AS total_docentes,
        SUM(COALESCE(d.qt_doc_bas_esco_sup_grad, 0)) AS docentes_superior,
        SUM(COALESCE(d.qt_doc_bas_vinculo_concur, 0)) AS docentes_concursados
    FROM clean.censo_escolas e
    LEFT JOIN clean.censo_matriculas m
      ON m.co_entidade = e.co_entidade AND m.nu_ano_censo = 2025
    LEFT JOIN clean.censo_docentes d
      ON d.co_entidade = e.co_entidade AND d.nu_ano_censo = 2025
    WHERE e.co_municipio IS NOT NULL AND e.tp_dependencia IS NOT NULL
      AND e.tp_situacao_funcionamento = 1    -- #479
    GROUP BY e.co_municipio, e.tp_dependencia
),

-- Último ano disponível por município + rede + etapa (IDEB/SAEB)
ultimo_ano_ideb AS (
    SELECT co_municipio, rede, etapa, MAX(ano) AS ano
    FROM clean.ideb_notas_escolas
    WHERE ideb_observado IS NOT NULL
    GROUP BY co_municipio, rede, etapa
),

-- Agregados de desempenho: média dos indicadores das escolas da rede no último ano
ideb_agregado AS (
    SELECT
        i.co_municipio,
        i.rede,
        i.etapa,
        ROUND(AVG(i.ideb_observado)::NUMERIC, 2) AS ideb_medio,
        ROUND(AVG(i.nota_media)::NUMERIC, 2) AS nota_media,
        ROUND(AVG(i.nota_matematica)::NUMERIC, 2) AS nota_matematica,
        ROUND(AVG(i.nota_portugues)::NUMERIC, 2) AS nota_portugues,
        MAX(i.ano) AS ano_ideb
    FROM clean.ideb_notas_escolas i
    JOIN ultimo_ano_ideb u
      ON u.co_municipio = i.co_municipio
     AND u.rede = i.rede
     AND u.etapa = i.etapa
     AND u.ano = i.ano
    WHERE i.ideb_observado IS NOT NULL
    GROUP BY i.co_municipio, i.rede, i.etapa
),

-- #925 (IO-04): o IDEB oficial do INEP da rede no município, na mesma
-- edição da média (clean.ideb_redes); a média das escolas só sem ele.
ideb_com_oficial AS (
    SELECT a.*, o.ideb_observado AS ideb_oficial
    FROM ideb_agregado a
    LEFT JOIN clean.ideb_redes o
      ON o.codigo_ibge = a.co_municipio
     AND o.rede = LOWER(a.rede)
     AND o.etapa = a.etapa
     AND o.ano = a.ano_ideb
     AND o.ideb_observado IS NOT NULL
),

-- Pivô: indicadores por etapa em colunas. O `rede` do IDEB é um rótulo
-- ('Federal'); clean.censo_code() devolve o código do dicionário.
ideb_pivot AS (
    SELECT
        co_municipio,
        clean.censo_code('clean.censo_escolas', 'tp_dependencia', LOWER(rede))::int AS tp_dependencia,
        MAX(CASE WHEN etapa = 'fundamental_i' THEN COALESCE(ideb_oficial, ideb_medio) END) AS ideb_fund_i,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN COALESCE(ideb_oficial, ideb_medio) END) AS ideb_fund_ii,
        MAX(CASE WHEN etapa = 'ensino_medio' THEN COALESCE(ideb_oficial, ideb_medio) END) AS ideb_medio,
        MAX(CASE WHEN etapa = 'fundamental_i' THEN CASE WHEN ideb_oficial IS NULL THEN 'media_escolas' ELSE 'inep' END END) AS ideb_origem_fund_i,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN CASE WHEN ideb_oficial IS NULL THEN 'media_escolas' ELSE 'inep' END END) AS ideb_origem_fund_ii,
        MAX(CASE WHEN etapa = 'ensino_medio' THEN CASE WHEN ideb_oficial IS NULL THEN 'media_escolas' ELSE 'inep' END END) AS ideb_origem_medio,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN nota_media END) AS nota_media_fund_ii,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN nota_matematica END) AS nota_matematica_fund_ii,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN nota_portugues END) AS nota_portugues_fund_ii,
        MAX(CASE WHEN etapa = 'ensino_medio' THEN nota_media END) AS nota_media_medio,
        MAX(CASE WHEN etapa = 'fundamental_i' THEN ano_ideb END) AS ano_ideb_fund_i,
        MAX(CASE WHEN etapa = 'fundamental_ii' THEN ano_ideb END) AS ano_ideb_fund_ii,
        MAX(CASE WHEN etapa = 'ensino_medio' THEN ano_ideb END) AS ano_ideb_medio,
        MAX(ano_ideb) AS ano_ideb
    FROM ideb_com_oficial
    WHERE clean.censo_code('clean.censo_escolas', 'tp_dependencia', LOWER(rede)) IS NOT NULL
    GROUP BY co_municipio, LOWER(rede)
)

-- SELECT final
SELECT
    rb.co_municipio::text,
    rb.no_municipio,
    rb.sg_uf,
    rb.no_regiao,
    rb.tp_dependencia AS codigo_rede,
    LOWER(clean.censo_label('clean.censo_escolas', 'tp_dependencia', rb.tp_dependencia::text)) AS rede,

    -- Escolas
    COALESCE(ea.total_escolas, 0) AS total_escolas,

    -- Etapas
    COALESCE(ea.total_etapas, 0) AS total_etapas,
    ea.media_etapas AS media_etapas,

    -- Matrículas
    COALESCE(ea.total_matriculas, 0) AS total_matriculas,
    COALESCE(ea.matriculas_infantil, 0) AS matriculas_infantil,
    COALESCE(ea.matriculas_creche, 0) AS matriculas_creche,
    COALESCE(ea.matriculas_pre, 0) AS matriculas_pre,
    COALESCE(ea.escolas_conveniadas, 0) AS escolas_conveniadas,
    COALESCE(ea.matriculas_creche_conveniada, 0) AS matriculas_creche_conveniada,
    COALESCE(ea.matriculas_pre_conveniada, 0) AS matriculas_pre_conveniada,
    COALESCE(ea.matriculas_fundamental, 0) AS matriculas_fundamental,
    COALESCE(ea.matriculas_fundamental_ai, 0) AS matriculas_fundamental_ai,
    COALESCE(ea.matriculas_fundamental_af, 0) AS matriculas_fundamental_af,
    COALESCE(ea.matriculas_medio, 0) AS matriculas_medio,
    COALESCE(ea.matriculas_profissional, 0) AS matriculas_profissional,
    COALESCE(ea.matriculas_eja, 0) AS matriculas_eja,
    COALESCE(ea.matriculas_especial, 0) AS matriculas_especial,
    COALESCE(ea.matriculas_integral, 0) AS matriculas_integral,

    -- Professores
    COALESCE(ea.total_docentes, 0) AS total_docentes,
    COALESCE(ea.docentes_superior, 0) AS docentes_superior,
    COALESCE(ea.docentes_concursados, 0) AS docentes_concursados,

    -- Desempenho
    ip.ideb_fund_i,
    ip.ideb_fund_ii,
    ip.ideb_medio,
    ip.ideb_origem_fund_i,
    ip.ideb_origem_fund_ii,
    ip.ideb_origem_medio,
    ip.nota_media_fund_ii,
    ip.nota_matematica_fund_ii,
    ip.nota_portugues_fund_ii,
    ip.nota_media_medio,
    ip.ano_ideb_fund_i,
    ip.ano_ideb_fund_ii,
    ip.ano_ideb_medio,
    ip.ano_ideb,

    -- Indicadores derivados
    CASE
        WHEN COALESCE(ea.total_docentes, 0) > 0
        THEN ROUND(COALESCE(ea.total_matriculas, 0)::NUMERIC / ea.total_docentes, 1)
        ELSE NULL
    END AS alunos_por_docente,

    CASE
        WHEN COALESCE(ea.total_escolas, 0) > 0
        THEN ROUND(COALESCE(ea.total_matriculas, 0)::NUMERIC / ea.total_escolas, 0)
        ELSE NULL
    END AS alunos_por_escola,

    CASE
        WHEN COALESCE(ea.total_docentes, 0) > 0
        THEN ROUND(COALESCE(ea.docentes_superior, 0)::NUMERIC / ea.total_docentes * 100, 2)
        ELSE NULL
    END AS perc_docentes_superior,

    CASE
        WHEN COALESCE(ea.total_docentes, 0) > 0
        THEN ROUND(COALESCE(ea.docentes_concursados, 0)::NUMERIC / ea.total_docentes * 100, 2)
        ELSE NULL
    END AS perc_docentes_concursados

FROM rede_base rb
LEFT JOIN escolas_agregado ea
  ON ea.co_municipio = rb.co_municipio AND ea.tp_dependencia = rb.tp_dependencia
LEFT JOIN ideb_pivot ip
  ON ip.co_municipio = rb.co_municipio AND ip.tp_dependencia = rb.tp_dependencia;

-- Índices e comentários
CREATE UNIQUE INDEX idx_mv_rede_escolas_municipio_rede ON analytics.mv_rede_escolas (co_municipio, codigo_rede);
CREATE INDEX idx_mv_rede_escolas_rede ON analytics.mv_rede_escolas (rede);
CREATE INDEX idx_mv_rede_escolas_uf ON analytics.mv_rede_escolas (sg_uf);

COMMENT ON MATERIALIZED VIEW analytics.mv_rede_escolas IS 'VIEW MATERIALIZADA - Rede de escolas por município e tipo de administração (federal, estadual, municipal, privada). Agrega as escolas em funcionamento (tp_situacao_funcionamento = 1, #479), com matrículas e professores do Censo Escolar 2025 e etapas oferecidas, com as privadas conveniadas com a prefeitura (#518; no DF, com o governo distrital, #545), e o desempenho IDEB/SAEB (último ano por etapa): o IDEB oficial do INEP da rede (#925), ou a média simples das escolas com nota onde o INEP não divulga a rede; as notas do SAEB são médias das escolas.';
COMMENT ON COLUMN analytics.mv_rede_escolas.co_municipio IS 'Código IBGE do município (7 dígitos)';
COMMENT ON COLUMN analytics.mv_rede_escolas.no_municipio IS 'Nome do municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.sg_uf IS 'Sigla da UF.';
COMMENT ON COLUMN analytics.mv_rede_escolas.no_regiao IS 'Regiao do pais.';
COMMENT ON COLUMN analytics.mv_rede_escolas.codigo_rede IS 'Codigo da dependencia administrativa (1 federal, 2 estadual, 3 municipal, 4 privada).';
COMMENT ON COLUMN analytics.mv_rede_escolas.rede IS 'Tipo de administração da rede (federal, estadual, municipal, privada), rótulo do dicionário do Censo';
COMMENT ON COLUMN analytics.mv_rede_escolas.total_escolas IS 'Escolas em funcionamento da rede no município (sem as paralisadas e extintas, #479)';
COMMENT ON COLUMN analytics.mv_rede_escolas.total_etapas IS 'Soma de etapas/modalidades oferecidas pelas escolas da rede no município (nro_etapas)';
COMMENT ON COLUMN analytics.mv_rede_escolas.media_etapas IS 'Média de etapas/modalidades oferecidas por escola da rede no município';
COMMENT ON COLUMN analytics.mv_rede_escolas.total_matriculas IS 'Total de matrículas na educação básica (Censo 2025)';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_infantil IS 'Matriculas na educacao infantil da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_creche IS 'Matrículas na creche da rede no município (#516).';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_pre IS 'Matrículas na pré-escola da rede no município (#516).';
COMMENT ON COLUMN analytics.mv_rede_escolas.escolas_conveniadas IS 'Escolas privadas em funcionamento com parceria ou convênio com a prefeitura (tp_poder_publico_parceria municipal ou estadual e municipal) ou, no DF, com o governo distrital (esfera estadual, #545). 0 nas redes públicas (#518).';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_creche_conveniada IS 'Matrículas em creche nas escolas privadas conveniadas com a prefeitura (no DF, com o governo distrital, #545); parte de matriculas_creche da rede privada (#518).';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_pre_conveniada IS 'Matrículas na pré-escola nas escolas privadas conveniadas com a prefeitura (no DF, com o governo distrital, #545); parte de matriculas_pre da rede privada (#518).';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_fundamental IS 'Matriculas no ensino fundamental (total) da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_fundamental_ai IS 'Matriculas no fundamental - anos iniciais da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_fundamental_af IS 'Matriculas no fundamental - anos finais da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_medio IS 'Matriculas no ensino medio da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_profissional IS 'Matriculas na educacao profissional da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_eja IS 'Matriculas na EJA da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_especial IS 'Matriculas na educacao especial da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.matriculas_integral IS 'Matriculas em tempo integral da rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.total_docentes IS 'Total de docentes na educação básica (Censo 2025)';
COMMENT ON COLUMN analytics.mv_rede_escolas.docentes_superior IS 'Docentes com ensino superior na rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.docentes_concursados IS 'Docentes com vinculo efetivo/concursado na rede no municipio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_fund_i IS 'IDEB da rede nos anos iniciais: o oficial do INEP (clean.ideb_redes) na última edição da rede; sem ele, a média das escolas (#925). A origem em ideb_origem_fund_i.';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_fund_ii IS 'IDEB da rede nos anos finais: o oficial do INEP na última edição da rede; sem ele, a média das escolas (#925). A origem em ideb_origem_fund_ii.';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_medio IS 'IDEB da rede no ensino médio: o oficial do INEP na última edição da rede; sem ele, a média das escolas (#925). A origem em ideb_origem_medio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_origem_fund_i IS 'De onde vem ideb_fund_i: inep (o oficial) ou media_escolas (#925).';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_origem_fund_ii IS 'De onde vem ideb_fund_ii: inep (o oficial) ou media_escolas (#925).';
COMMENT ON COLUMN analytics.mv_rede_escolas.ideb_origem_medio IS 'De onde vem ideb_medio: inep (o oficial) ou media_escolas (#925).';
COMMENT ON COLUMN analytics.mv_rede_escolas.nota_media_fund_ii IS 'Proficiencia media (Matematica+Portugues) nos anos finais.';
COMMENT ON COLUMN analytics.mv_rede_escolas.nota_matematica_fund_ii IS 'Proficiencia media em Matematica nos anos finais.';
COMMENT ON COLUMN analytics.mv_rede_escolas.nota_portugues_fund_ii IS 'Proficiencia media em Lingua Portuguesa nos anos finais.';
COMMENT ON COLUMN analytics.mv_rede_escolas.nota_media_medio IS 'Proficiencia media (Matematica+Portugues) no ensino medio.';
COMMENT ON COLUMN analytics.mv_rede_escolas.ano_ideb_fund_i IS 'Edição do IDEB de ideb_fund_i (a última da rede nos anos iniciais; #1091).';
COMMENT ON COLUMN analytics.mv_rede_escolas.ano_ideb_fund_ii IS 'Edição do IDEB de ideb_fund_ii (a última da rede nos anos finais; #1091).';
COMMENT ON COLUMN analytics.mv_rede_escolas.ano_ideb_medio IS 'Edição do IDEB de ideb_medio (a última da rede no ensino médio; #1091).';
COMMENT ON COLUMN analytics.mv_rede_escolas.ano_ideb IS 'A maior edição do IDEB/SAEB entre as etapas da rede. A edição de cada etapa está em ano_ideb_fund_i, ano_ideb_fund_ii e ano_ideb_medio (#1091).';
COMMENT ON COLUMN analytics.mv_rede_escolas.alunos_por_docente IS 'Razao matriculas/docentes; carga de alunos por professor.';
COMMENT ON COLUMN analytics.mv_rede_escolas.alunos_por_escola IS 'Razao matriculas/escolas em funcionamento; porte medio das escolas da rede.';
COMMENT ON COLUMN analytics.mv_rede_escolas.perc_docentes_superior IS 'Percentual de docentes com ensino superior.';
COMMENT ON COLUMN analytics.mv_rede_escolas.perc_docentes_concursados IS 'Percentual de docentes efetivos/concursados.';

COMMIT;
