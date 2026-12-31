-- Deploy edumaps:folha_equipe to pg
-- requires: folha_acumulo
--
-- #1116 (rodada BP, BP-01): a equipe da escola e da rede pela folha do
-- SIOPE, por escola e mês. A pessoa é o CPF mascarado mais o nome, contada
-- uma vez por escola (as linhas por fonte não somam).
--  * funções (agrupadas): magistério (tipo do SIOPE), auxiliar educacional
--    e apoio e administração (o resto); quem tem duas funções na escola
--    conta nas duas;
--  * vínculos: efetivo, temporário e outros (cedido, comissionado...); quem
--    tem dois vínculos na escola conta nos dois;
--  * multi_escola: quem está em 2 ou mais escolas da mesma rede no mês;
--  * a linha cod_inep = 99999999 de cada rede conta quem está SÓ no total da
--    Secretaria (sem escola na folha).
-- Só contagens (pública, analytics). Os nomes vêm da folha, na hora, para a
-- conta da escola e da rede (D-BP-1).
-- Município a município (índice do cod_municipio), dentro da carga da folha.

BEGIN;

CREATE TABLE analytics.folha_equipe_escola (
  ano          integer  NOT NULL,
  mes          smallint NOT NULL,
  cod6         text     NOT NULL,
  cod_inep     bigint   NOT NULL,
  pessoas      integer  NOT NULL,
  magisterio   integer  NOT NULL,
  auxiliar     integer  NOT NULL,
  apoio        integer  NOT NULL,
  efetivos     integer  NOT NULL,
  temporarios  integer  NOT NULL,
  outros       integer  NOT NULL,
  multi_escola integer  NOT NULL,
  PRIMARY KEY (ano, mes, cod6, cod_inep)
);
CREATE INDEX folha_equipe_escola_inep ON analytics.folha_equipe_escola (cod_inep, ano, mes);
COMMENT ON TABLE analytics.folha_equipe_escola IS
'#1116: a equipe de cada escola pela folha do SIOPE, por mês: pessoas distintas, por função agrupada e vínculo, e quantas estão em 2 ou mais escolas da rede. cod_inep 99999999: quem está só no total da Secretaria.';

CREATE OR REPLACE FUNCTION analytics.folha_funcao(p_tipo text, p_categoria text) RETURNS text
LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN p_tipo = 'Profissionais do magistério' THEN 'magisterio'
              WHEN p_categoria = 'Auxiliar/Assistente Educacional' THEN 'auxiliar'
              ELSE 'apoio' END
$$;
COMMENT ON FUNCTION analytics.folha_funcao(text, text) IS
'#1116: a função agrupada da folha do SIOPE: magisterio (pelo tipo), auxiliar (Auxiliar/Assistente Educacional) ou apoio (o resto).';

CREATE OR REPLACE FUNCTION analytics.folha_vinculo(p_situacao text) RETURNS text
LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE p_situacao WHEN 'Efetivo' THEN 'efetivo' WHEN 'Temporário' THEN 'temporario' ELSE 'outro' END
$$;

CREATE OR REPLACE FUNCTION analytics.refresh_folha_equipe_municipio(p_ano integer, p_cod6 text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  DELETE FROM analytics.folha_equipe_escola WHERE ano = p_ano AND cod6 = p_cod6;
  INSERT INTO analytics.folha_equipe_escola
    WITH u AS (
      SELECT DISTINCT
             CASE left(r.mes, 3) WHEN 'Jan' THEN 1 WHEN 'Fev' THEN 2 WHEN 'Mar' THEN 3 WHEN 'Abr' THEN 4
               WHEN 'Mai' THEN 5 WHEN 'Jun' THEN 6 WHEN 'Jul' THEN 7 WHEN 'Ago' THEN 8
               WHEN 'Set' THEN 9 WHEN 'Out' THEN 10 WHEN 'Nov' THEN 11 WHEN 'Dez' THEN 12 END AS mes,
             CASE WHEN r.cod_inep IS NULL OR r.cod_inep IN (99999999, 99999998) THEN 99999999 ELSE r.cod_inep END AS e,
             r.cpf, r.nome_profissional,
             analytics.folha_funcao(r.tipo, r.categoria) AS funcao,
             analytics.folha_vinculo(r.situacao) AS vinculo
        FROM clean.remuneracao_municipal r
       WHERE r.cod_municipio = p_cod6 AND r.ano = p_ano AND r.cpf IS NOT NULL AND r.nome_profissional IS NOT NULL
    ), p AS (   -- por pessoa e mês: em quantas escolas (sem o total da Secretaria)
      SELECT mes, cpf, nome_profissional,
             count(DISTINCT e) FILTER (WHERE e <> 99999999) AS escolas
        FROM u WHERE mes IS NOT NULL GROUP BY 1, 2, 3
    )
    SELECT p_ano, u.mes, p_cod6, u.e,
           count(DISTINCT (u.cpf, u.nome_profissional))::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE funcao = 'magisterio')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE funcao = 'auxiliar')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE funcao = 'apoio')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE vinculo = 'efetivo')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE vinculo = 'temporario')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE vinculo = 'outro')::int,
           count(DISTINCT (u.cpf, u.nome_profissional)) FILTER (WHERE p.escolas >= 2 AND u.e <> 99999999)::int
      FROM u JOIN p USING (mes, cpf, nome_profissional)
     -- a linha do total da Secretaria conta só quem não tem escola no mês
     WHERE u.e <> 99999999 OR p.escolas = 0
     GROUP BY 1, 2, 3, 4;
END;
$f$;

CREATE OR REPLACE FUNCTION analytics.refresh_folha_equipe(p_ano integer DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE r record;
BEGIN
  IF p_ano IS NULL THEN
    DELETE FROM analytics.folha_equipe_escola WHERE ano NOT IN (SELECT DISTINCT ano FROM clean.remuneracao_municipal);
  END IF;
  FOR r IN SELECT DISTINCT ano, cod_municipio::text AS cod6 FROM clean.remuneracao_municipal
            WHERE p_ano IS NULL OR ano = p_ano ORDER BY 1, 2 LOOP
    PERFORM analytics.refresh_folha_equipe_municipio(r.ano, r.cod6);
  END LOOP;
END;
$f$;
COMMENT ON FUNCTION analytics.refresh_folha_equipe(integer) IS
'#1116: recalcula a equipe das escolas pela folha do SIOPE, município a município. Chamada pela analytics.refresh_salario_rede().';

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
  PERFORM analytics.refresh_folha_equipe();                                 -- #1116
END;
$$;

SELECT analytics.refresh_folha_equipe();

COMMIT;
