-- Deploy edumaps:remuneracao_rotulos to pg
-- requires: folha_escola_ano
--
-- #1026: a carga nacional da folha de 2025 no LXC (30,9 mi de linhas, 5.308
-- municípios) chegou com a letra perdida e codificada duas vezes no tipo
-- ("Profissionais do magistï¿½rio", "Outros profissionais da educaï¿½ï¿½o") e
-- no mês ("Marï¿½o"). As consultas do salário e do piso filtram
-- tipo = 'Profissionais do magistério' e só achavam 13 municípios. São
-- rótulos fixos: o conserto é sem perda. A carga do job do SIOPE já conserta
-- o tipo (Gastos.pm) e, desde esta change, o mês.
--
-- clean.corrige_rotulos_remuneracao(cod) conserta um município (ou todos,
-- sem argumento). Numa base grande, rodar antes por partes, com VACUUM entre
-- elas (db/corrige_rotulos_folha.sh): numa transação só, as 31 mi de linhas
-- reescritas não cabem no disco do LXC (8 GB livres). Aqui, a chamada sem
-- argumento acha zero linhas.

BEGIN;

CREATE OR REPLACE FUNCTION clean.corrige_rotulos_remuneracao(p_cod text DEFAULT NULL) RETURNS bigint
LANGUAGE plpgsql AS $f$
DECLARE
  n bigint;
BEGIN
  UPDATE clean.remuneracao_municipal
     SET tipo = CASE WHEN tipo ~ '^Profissionais do magist(ï¿½|�)rio$' THEN 'Profissionais do magistério'
                     WHEN tipo ~ '^Outros profissionais da educa(ï¿½|�){2}o$' THEN 'Outros profissionais da educação'
                     ELSE tipo END,
         mes  = CASE WHEN mes ~ '^Mar(ï¿½|�)o$' THEN 'Março' ELSE mes END
   WHERE (p_cod IS NULL OR cod_municipio = p_cod)
     AND (tipo ~ '(ï¿½|�)' OR mes ~ '^Mar(ï¿½|�)o$');
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END;
$f$;

COMMENT ON FUNCTION clean.corrige_rotulos_remuneracao(text) IS
'#1026: conserta o tipo e o mês da folha do SIOPE com a letra perdida (ï¿½ ou U+FFFD) num município (cod_municipio, 6 dígitos) ou em todos. Devolve as linhas alteradas. Numa base grande, por partes: db/corrige_rotulos_folha.sh.';

SELECT clean.corrige_rotulos_remuneracao();

COMMIT;
