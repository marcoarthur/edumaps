-- Deploy edumaps:analytics_escola_territorio to pg
-- requires: censo2022_setor_instrucao_saneamento
-- requires: censo2022_setor_renda_responsavel
-- requires: malha_setor_censitario
--
-- #690 (épico #689, o contexto do IDEB): a escola no território, versão
-- `contexto-v1`. Liga cada escola em funcionamento ao setor censitário do
-- Censo 2022 que contém a coordenada dela (a leitura do TGI de Epifânio,
-- 2025) e guarda os indicadores do setor, prontos por escola.
--
-- * Ponto-em-polígono (ST_Contains, SIRGAS 2000 / 4674) com a coordenada do
--   Censo Escolar do ano pedido (padrão: o mais recente).
-- * O setor tem de ser do município da escola. Sem coordenada, ou com a
--   coordenada fora de qualquer setor do município, a escola fica SEM setor,
--   com o motivo (`sem_coordenada`, `fora_do_municipio`). Nunca recebe um
--   setor vizinho em silêncio.
-- * Supressão por variável (#154): cada proporção fica NULL só quando alguma
--   contagem de que ela depende é NULL no setor (o IBGE grava "X" → NULL).
--   O flag `supressao_celula_pequena` do setor quer dizer "alguma célula
--   suprimida" (409 mil dos 468 mil setores) e vira só a marca
--   `setor_suprimido`.
-- * Sem fonte no Censo 2022 por setor (#238): escolaridade e renda per
--   capita. A renda é a média do responsável (`rend_media`).
-- * Proporções em 0–1, como em clean.escola_entorno_socioeconomico; o
--   saneamento segue a mesma classificação (change
--   escola_entorno_socioeconomico_saneamento).
--
-- A área de influência (arealização por raio) continua em
-- clean.escola_entorno_socioeconomico; esta tabela é o setor da escola.

BEGIN;

CREATE TABLE analytics.escola_territorio (
  co_entidade            BIGINT      NOT NULL,
  nu_ano_censo           INTEGER     NOT NULL,
  codigo_ibge            TEXT,
  codigo_setor           TEXT,
  motivo_sem_setor       TEXT,
  setor_suprimido        BOOLEAN,
  situacao_setor         TEXT,
  pop_total              INTEGER,
  renda_media            NUMERIC,
  pct_branca             NUMERIC,
  pct_preta              NUMERIC,
  pct_parda              NUMERIC,
  pct_indigena           NUMERIC,
  pct_analfabeto_15mais  NUMERIC,
  pct_esgoto_inadequado  NUMERIC,
  pct_agua_sem_rede      NUMERIC,
  versao                 TEXT        NOT NULL DEFAULT 'contexto-v1',
  computado_em           TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_escola_territorio PRIMARY KEY (co_entidade, nu_ano_censo),
  CONSTRAINT escola_territorio_motivo_ck CHECK (
    (codigo_setor IS NULL) = (motivo_sem_setor IS NOT NULL)
    AND (motivo_sem_setor IS NULL OR motivo_sem_setor IN ('sem_coordenada', 'fora_do_municipio'))
  )
);

CREATE INDEX ix_escola_territorio_setor  ON analytics.escola_territorio (codigo_setor);
CREATE INDEX ix_escola_territorio_ibge   ON analytics.escola_territorio (codigo_ibge, nu_ano_censo);

COMMENT ON TABLE analytics.escola_territorio IS
'#690 (épico #689): a escola no setor censitário do Censo 2022 que contém a coordenada dela, com os indicadores do setor (contexto-v1). Sem setor: motivo_sem_setor. Supressão por variável (NULL = ausente, nunca zero). Populada por analytics.refresh_escola_territorio() (task Minion refresh_escola_territorio).';
COMMENT ON COLUMN analytics.escola_territorio.co_entidade IS 'Código INEP da escola (clean.censo_escolas.co_entidade).';
COMMENT ON COLUMN analytics.escola_territorio.nu_ano_censo IS 'Ano do Censo Escolar da coordenada.';
COMMENT ON COLUMN analytics.escola_territorio.codigo_ibge IS 'Município da escola (7 dígitos).';
COMMENT ON COLUMN analytics.escola_territorio.codigo_setor IS 'Setor censitário do Censo 2022 que contém a escola; NULL quando sem setor.';
COMMENT ON COLUMN analytics.escola_territorio.motivo_sem_setor IS 'sem_coordenada | fora_do_municipio (coordenada fora de qualquer setor do município da escola).';
COMMENT ON COLUMN analytics.escola_territorio.setor_suprimido IS 'O setor tem alguma célula suprimida por sigilo (IBGE "X"); as variáveis afetadas ficam NULL.';
COMMENT ON COLUMN analytics.escola_territorio.renda_media IS 'Rendimento nominal médio mensal do responsável pelo domicílio no setor (R$). A renda per capita não é publicada por setor (#238).';
COMMENT ON COLUMN analytics.escola_territorio.pct_preta IS 'Proporção (0–1) de pessoas pretas entre as de cor declarada no setor; idem pct_branca, pct_parda, pct_indigena.';
COMMENT ON COLUMN analytics.escola_territorio.pct_analfabeto_15mais IS 'Proporção (0–1) de pessoas de 15 anos ou mais que não sabem ler e escrever.';
COMMENT ON COLUMN analytics.escola_territorio.pct_esgoto_inadequado IS 'Proporção (0–1) de DPPO com esgoto inadequado (fossa rudimentar, vala, rio/lago ou inexistente).';
COMMENT ON COLUMN analytics.escola_territorio.pct_agua_sem_rede IS 'Proporção (0–1) de DPPO sem água da rede geral.';
COMMENT ON COLUMN analytics.escola_territorio.versao IS 'Versão citável do método (contexto-v1).';

-- ---------------------------------------------------------------------------
-- refresh_escola_territorio(): (re)materializa de forma idempotente.
--
--   p_ano          ano do Censo Escolar (NULL = o mais recente)
--   p_uf           filtro opcional por UF (lote)
--   p_co_entidades filtro opcional por escola (testes / incremental)
--
-- Devolve o número de linhas gravadas.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION analytics.refresh_escola_territorio(
  p_ano          integer  DEFAULT NULL,
  p_uf           text     DEFAULT NULL,
  p_co_entidades bigint[] DEFAULT NULL
)
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
  v_ano integer := COALESCE(p_ano, (SELECT max(nu_ano_censo) FROM clean.censo_escolas));
  v_n   integer;
BEGIN
  INSERT INTO analytics.escola_territorio AS t
    (co_entidade, nu_ano_censo, codigo_ibge, codigo_setor, motivo_sem_setor, setor_suprimido, situacao_setor,
     pop_total, renda_media, pct_branca, pct_preta, pct_parda, pct_indigena,
     pct_analfabeto_15mais, pct_esgoto_inadequado, pct_agua_sem_rede, versao, computado_em)
  SELECT e.co_entidade, v_ano, e.co_municipio::text, s.codigo_setor,
         CASE WHEN e.geometry IS NULL THEN 'sem_coordenada'
              WHEN s.codigo_setor IS NULL THEN 'fora_do_municipio' END,
         c.supressao_celula_pequena, s.situacao_setor,
         c.pop_total, c.rend_media,
         c.cor_branca::numeric   / NULLIF(c.cor_branca + c.cor_preta + c.cor_amarela + c.cor_parda + c.cor_indigena, 0),
         c.cor_preta::numeric    / NULLIF(c.cor_branca + c.cor_preta + c.cor_amarela + c.cor_parda + c.cor_indigena, 0),
         c.cor_parda::numeric    / NULLIF(c.cor_branca + c.cor_preta + c.cor_amarela + c.cor_parda + c.cor_indigena, 0),
         c.cor_indigena::numeric / NULLIF(c.cor_branca + c.cor_preta + c.cor_amarela + c.cor_parda + c.cor_indigena, 0),
         c.alf_nao_sabe_15mais::numeric / NULLIF(c.alf_sabe_15mais + c.alf_nao_sabe_15mais, 0),
         (c.dom_esgoto_fossa_rudimentar + c.dom_esgoto_vala + c.dom_esgoto_rio + c.dom_esgoto_inexistente)::numeric
           / NULLIF(c.dom_esgoto_rede + c.dom_esgoto_fossa_septica_rede + c.dom_esgoto_fossa_septica
                    + c.dom_esgoto_fossa_rudimentar + c.dom_esgoto_vala + c.dom_esgoto_rio
                    + c.dom_esgoto_outra + c.dom_esgoto_inexistente, 0),
         ((c.dom_agua_rede + c.dom_agua_poco_profundo + c.dom_agua_poco_raso + c.dom_agua_nascente
           + c.dom_agua_carro_pipa + c.dom_agua_chuva + c.dom_agua_rio + c.dom_agua_outra) - c.dom_agua_rede)::numeric
           / NULLIF(c.dom_agua_rede + c.dom_agua_poco_profundo + c.dom_agua_poco_raso + c.dom_agua_nascente
                    + c.dom_agua_carro_pipa + c.dom_agua_chuva + c.dom_agua_rio + c.dom_agua_outra, 0),
         'contexto-v1', now()
    FROM clean.censo_escolas e
    LEFT JOIN LATERAL (
      SELECT m.codigo_setor, m.situacao_setor
        FROM clean.malha_setor_censitario m
       WHERE e.geometry IS NOT NULL
         AND m.codigo_ibge = e.co_municipio::text
         AND ST_Contains(m.geometry, ST_SetSRID(e.geometry, 4674))
       ORDER BY m.codigo_setor
       LIMIT 1
    ) s ON true
    LEFT JOIN clean.censo2022_setor c ON c.codigo_setor = s.codigo_setor
   WHERE e.nu_ano_censo = v_ano
     AND e.tp_situacao_funcionamento = 1
     AND (p_uf IS NULL OR e.sg_uf = p_uf)
     AND (p_co_entidades IS NULL OR e.co_entidade = ANY (p_co_entidades))
  ON CONFLICT (co_entidade, nu_ano_censo) DO UPDATE SET
    codigo_ibge = EXCLUDED.codigo_ibge, codigo_setor = EXCLUDED.codigo_setor,
    motivo_sem_setor = EXCLUDED.motivo_sem_setor, setor_suprimido = EXCLUDED.setor_suprimido,
    situacao_setor = EXCLUDED.situacao_setor, pop_total = EXCLUDED.pop_total, renda_media = EXCLUDED.renda_media,
    pct_branca = EXCLUDED.pct_branca, pct_preta = EXCLUDED.pct_preta, pct_parda = EXCLUDED.pct_parda,
    pct_indigena = EXCLUDED.pct_indigena, pct_analfabeto_15mais = EXCLUDED.pct_analfabeto_15mais,
    pct_esgoto_inadequado = EXCLUDED.pct_esgoto_inadequado, pct_agua_sem_rede = EXCLUDED.pct_agua_sem_rede,
    versao = EXCLUDED.versao, computado_em = EXCLUDED.computado_em;
  GET DIAGNOSTICS v_n = ROW_COUNT;
  RETURN v_n;
END;
$$;

COMMENT ON FUNCTION analytics.refresh_escola_territorio(integer, text, bigint[]) IS
'#690: (re)materializa analytics.escola_territorio (contexto-v1). Idempotente (UPSERT). Filtros opcionais: ano do Censo Escolar, UF, escolas.';

COMMIT;
