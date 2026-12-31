-- Deploy edumaps:folha_acumulo to pg
-- requires: folha_escola_ano_pedaco_menor
--
-- #1117 (rodada BP, BP-02): o indício de acúmulo na folha do SIOPE, por rede
-- municipal e mês. A pessoa é o CPF mascarado mais o nome. Ela conta uma vez
-- por município, escola, categoria e carga: o SIOPE repete a pessoa na mesma
-- escola em linhas por fonte (em MT, dez/2025, a soma pelas linhas dava 5.695
-- pessoas acima de 60 h; sem as linhas repetidas, 123).
--
-- Duas tabelas:
--  * clean.folha_acumulo_pessoa: só as pessoas marcadas (carga somada acima
--    de 60 h ou na folha de 2 ou mais municípios), uma linha por município em
--    que aparecem. Tem nome: SEM GRANT ao edumaps_leitor (interna). Só a conta
--    da própria rede vê (decisão D-BP-1, 2026-12-30).
--  * analytics.folha_acumulo_rede: as contagens por rede e mês, públicas.
--
-- Aos pedaços (ano e o primeiro dígito visível do CPF mascarado, mais um
-- pedaço para CPF fora do padrão): a pessoa fica inteira num pedaço, mesmo
-- entre municípios, e a folha nacional (32,5 mi de linhas) não é ordenada de
-- uma vez (#963).

BEGIN;

CREATE TABLE clean.folha_acumulo_pessoa (
  ano               integer  NOT NULL,
  mes               smallint NOT NULL,
  cod6              text     NOT NULL,
  pedaco            text     NOT NULL,
  cpf               text     NOT NULL,
  nome_profissional text     NOT NULL,
  carga_rede        integer,
  carga_total       integer,
  escolas_rede      integer  NOT NULL,
  municipios        integer  NOT NULL,
  outros_cod6       text[]   NOT NULL DEFAULT '{}',
  acima_60          boolean  NOT NULL,
  outro_municipio   boolean  NOT NULL,
  PRIMARY KEY (ano, mes, cod6, cpf, nome_profissional)
);
CREATE INDEX folha_acumulo_pessoa_pedaco ON clean.folha_acumulo_pessoa (ano, pedaco);
COMMENT ON TABLE clean.folha_acumulo_pessoa IS
'#1117: as pessoas da folha do SIOPE com carga somada acima de 60 h ou em 2 ou mais municípios, por rede e mês (indício, não irregularidade). Interna: sem GRANT ao edumaps_leitor; a conta da própria rede vê.';

CREATE TABLE analytics.folha_acumulo_rede (
  ano             integer  NOT NULL,
  mes             smallint NOT NULL,
  cod6            text     NOT NULL,
  pedaco          text     NOT NULL,
  pessoas         integer  NOT NULL,
  acima_60        integer  NOT NULL,
  acima_80        integer  NOT NULL,
  outro_municipio integer  NOT NULL,
  algum           integer  NOT NULL,
  PRIMARY KEY (ano, mes, cod6, pedaco)
);
COMMENT ON TABLE analytics.folha_acumulo_rede IS
'#1117: as contagens do indício de acúmulo por rede, mês e pedaço do CPF (somar os pedaços). pessoas: distintas na rede no mês; acima_60/acima_80: carga somada em todos os municípios; outro_municipio: na folha de 2 ou mais; algum: uma das duas.';

CREATE OR REPLACE FUNCTION analytics.refresh_folha_acumulo_pedaco(p_ano integer, p_pedaco text) RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $f$
DECLARE
  v_de  text := CASE WHEN p_pedaco ~ '^[0-9]$' THEN 'xxx.' || p_pedaco END;
  -- O limite de cima é o dígito seguido de 'z's: a ordenação do banco
  -- (pt_BR/en_US) ignora a pontuação, então 'xxx.:' valeria 'xxx' e
  -- 'xxx.10' viria antes de 'xxx.9'. Com 'xxx.9zzz…' o pedaço vale nas duas
  -- ordenações e o índice do CPF segue em uso.
  v_ate text := CASE WHEN p_pedaco ~ '^[0-9]$' THEN 'xxx.' || p_pedaco || 'zzzzzzzzzzzzzzzz' END;
BEGIN
  DELETE FROM clean.folha_acumulo_pessoa WHERE ano = p_ano AND pedaco = p_pedaco;
  DELETE FROM analytics.folha_acumulo_rede WHERE ano = p_ano AND pedaco = p_pedaco;

  CREATE TEMP TABLE _acu_pr ON COMMIT DROP AS
    WITH u AS (
      SELECT DISTINCT r.ano,
             CASE left(r.mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
               WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS mes,
             r.cod_municipio::text AS cod6, coalesce(r.cod_inep, 0) AS e, r.categoria, r.carga_horaria AS c,
             r.cpf, r.nome_profissional
        FROM clean.remuneracao_municipal r
       WHERE r.ano = p_ano AND r.cpf IS NOT NULL AND r.nome_profissional IS NOT NULL
         AND CASE WHEN v_de IS NOT NULL THEN r.cpf >= v_de AND r.cpf < v_ate
                  ELSE r.cpf !~ '^xxx\.[0-9]' END
    )
    SELECT ano, mes, cod6, cpf, nome_profissional,
           sum(c)::int AS carga_rede,
           (count(DISTINCT e) FILTER (WHERE e NOT IN (0, 99999999, 99999998)))::int AS escolas_rede
      FROM u WHERE mes IS NOT NULL
     GROUP BY 1, 2, 3, 4, 5;

  CREATE TEMP TABLE _acu_pt ON COMMIT DROP AS
    SELECT ano, mes, cpf, nome_profissional,
           sum(carga_rede)::int AS carga_total, count(*)::int AS municipios,
           array_agg(cod6 ORDER BY cod6) AS cods
      FROM _acu_pr GROUP BY 1, 2, 3, 4;

  INSERT INTO clean.folha_acumulo_pessoa
    SELECT pr.ano, pr.mes, pr.cod6, p_pedaco, pr.cpf, pr.nome_profissional,
           pr.carga_rede, pt.carga_total, pr.escolas_rede, pt.municipios,
           array_remove(pt.cods, pr.cod6),
           coalesce(pt.carga_total > 60, false), pt.municipios > 1
      FROM _acu_pr pr JOIN _acu_pt pt USING (ano, mes, cpf, nome_profissional)
     WHERE pt.carga_total > 60 OR pt.municipios > 1;

  INSERT INTO analytics.folha_acumulo_rede
    SELECT pr.ano, pr.mes, pr.cod6, p_pedaco,
           count(*)::int,
           (count(*) FILTER (WHERE pt.carga_total > 60))::int,
           (count(*) FILTER (WHERE pt.carga_total > 80))::int,
           (count(*) FILTER (WHERE pt.municipios > 1))::int,
           (count(*) FILTER (WHERE pt.carga_total > 60 OR pt.municipios > 1))::int
      FROM _acu_pr pr JOIN _acu_pt pt USING (ano, mes, cpf, nome_profissional)
     GROUP BY 1, 2, 3;

  DROP TABLE _acu_pr;
  DROP TABLE _acu_pt;
END;
$f$;

-- Todos os pedaços (ou só os de um ano), e tira os anos que saíram da folha.
CREATE OR REPLACE FUNCTION analytics.refresh_folha_acumulo(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql
AS $f$
DECLARE
  a integer;
  p text;
BEGIN
  IF p_ano IS NULL THEN
    DELETE FROM clean.folha_acumulo_pessoa WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
    DELETE FROM analytics.folha_acumulo_rede WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
  END IF;
  FOR a IN SELECT DISTINCT ano FROM clean.remuneracao_municipal
            WHERE p_ano IS NULL OR ano = p_ano ORDER BY 1 LOOP
    FOREACH p IN ARRAY ARRAY['0','1','2','3','4','5','6','7','8','9','outro'] LOOP
      PERFORM analytics.refresh_folha_acumulo_pedaco(a, p);
    END LOOP;
  END LOOP;
END;
$f$;

COMMENT ON FUNCTION analytics.refresh_folha_acumulo(integer) IS
'#1117: recalcula o indício de acúmulo da folha do SIOPE aos pedaços (ano e o primeiro dígito visível do CPF mascarado). Chamada pela analytics.refresh_salario_rede() no fim de cada carga da folha.';

CREATE OR REPLACE FUNCTION analytics.refresh_salario_rede() RETURNS void
LANGUAGE plpgsql
SET work_mem = '64MB'
AS $$
BEGIN
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_salario_rede_md;
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes;            -- #947
  REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_folha_mes_municipio;  -- #947
  PERFORM analytics.refresh_folha_escola_ano();                             -- #963 (depois das de cima)
  PERFORM analytics.refresh_folha_acumulo();                                -- #1117
END;
$$;

-- No deploy, o cálculo de agora. No LXC (a folha nacional), conferir o tempo
-- e o espaço em disco antes (8 GB livres, #963).
SELECT analytics.refresh_folha_acumulo();

COMMIT;
