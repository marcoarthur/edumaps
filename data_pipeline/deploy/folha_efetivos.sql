-- Deploy edumaps:folha_efetivos to pg
-- requires: folha_mes_referencia
--
-- #1121 (rodada EQ, EQ-01): os efetivos da folha de cada rede, pela
-- estratégia 18.1 do PNE (Lei 13.005/2014, meta 18): ao menos 90% do
-- magistério e 50% dos não docentes em cargo de provimento efetivo.
-- Por rede e mês, pessoas distintas (o CPF mascarado mais o nome) da rede
-- inteira (escolas e total da Secretaria):
--  * magistério: o tipo 'Profissionais do magistério' do SIOPE; o resto é
--    não docente (analytics.folha_funcao <> 'magisterio');
--  * efetivo: ao menos um vínculo 'Efetivo' na função no mês;
--  * sem_vinculo: pessoas da rede sem vínculo efetivo nem temporário (a rede
--    declarou 'Outros', cedido, comissionado). Quando são a maioria, a parte
--    de efetivos não diz nada (Barão de Melgaço, MT, dez/2025: todos 'Outros').
-- Só contagens (analytics). Referência, não veredito (D-EQ-2): é a folha
-- declarada ao SIOPE; cedidos e comissionados contam como não efetivos.

BEGIN;

CREATE TABLE analytics.folha_efetivos_rede (
  ano                    integer  NOT NULL,
  mes                    smallint NOT NULL,
  cod6                   text     NOT NULL,
  magisterio             integer  NOT NULL,
  magisterio_efetivos    integer  NOT NULL,
  nao_docentes           integer  NOT NULL,
  nao_docentes_efetivos  integer  NOT NULL,
  pessoas                integer  NOT NULL,
  sem_vinculo            integer  NOT NULL,
  PRIMARY KEY (ano, mes, cod6)
);
COMMENT ON TABLE analytics.folha_efetivos_rede IS
'#1121: pessoas distintas da folha do SIOPE de cada rede por mês, no magistério e nos não docentes, e quantas com vínculo efetivo (estratégia 18.1 do PNE: 90% e 50%).';

CREATE OR REPLACE FUNCTION analytics.refresh_folha_efetivos_municipio(p_ano integer, p_cod6 text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  DELETE FROM analytics.folha_efetivos_rede WHERE ano = p_ano AND cod6 = p_cod6;
  INSERT INTO analytics.folha_efetivos_rede
    WITH u AS (
      SELECT CASE left(r.mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
               WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS mes,
             r.cpf, r.nome_profissional,
             analytics.folha_funcao(r.tipo, r.categoria) = 'magisterio' AS mag,
             bool_or(r.situacao = 'Efetivo') AS efetivo,
             bool_or(r.situacao IN ('Efetivo', 'Temporário')) AS com_vinculo
        FROM clean.remuneracao_municipal r
       WHERE r.cod_municipio = p_cod6 AND r.ano = p_ano AND r.cpf IS NOT NULL AND r.nome_profissional IS NOT NULL
       GROUP BY 1, 2, 3, 4
    )
    SELECT p_ano, mes, p_cod6,
           count(*) FILTER (WHERE mag)::int, count(*) FILTER (WHERE mag AND efetivo)::int,
           count(*) FILTER (WHERE NOT mag)::int, count(*) FILTER (WHERE NOT mag AND efetivo)::int,
           count(DISTINCT (cpf, nome_profissional))::int,
           count(DISTINCT (cpf, nome_profissional)) FILTER (WHERE NOT com_vinculo_pessoa)::int
      FROM (SELECT u.*, bool_or(com_vinculo) OVER (PARTITION BY mes, cpf, nome_profissional) AS com_vinculo_pessoa FROM u) u
     WHERE mes IS NOT NULL GROUP BY mes;
END;
$f$;

CREATE OR REPLACE FUNCTION analytics.refresh_folha_equipe(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE r record;
BEGIN
  IF p_ano IS NULL THEN
    DELETE FROM analytics.folha_equipe_escola WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
    DELETE FROM analytics.folha_efetivos_rede WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
  END IF;
  FOR r IN SELECT DISTINCT ano, cod_municipio::text AS cod6 FROM clean.remuneracao_municipal
            WHERE p_ano IS NULL OR ano = p_ano ORDER BY 1, 2 LOOP
    PERFORM analytics.refresh_folha_equipe_municipio(r.ano, r.cod6);
    PERFORM analytics.refresh_folha_efetivos_municipio(r.ano, r.cod6);   -- #1121
  END LOOP;
END;
$f$;

DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT DISTINCT ano, cod_municipio::text AS cod6 FROM clean.remuneracao_municipal ORDER BY 1, 2 LOOP
    PERFORM analytics.refresh_folha_efetivos_municipio(r.ano, r.cod6);
  END LOOP;
END $$;

COMMIT;
