-- Deploy edumaps:pdde_fnde_indice_inep to pg
-- requires: pdde_fnde
--
-- #719: a ligação v2 (uex-escola-v2) pergunta "a escola tem par no FNDE?"
-- por INEP; sem índice, a consulta das UEx não ligadas passava de 30 s.

BEGIN;

CREATE INDEX ix_pdde_fnde_repasse_inep ON clean.pdde_fnde_repasse (codigo_inep) WHERE cnpj_uex IS NOT NULL;

COMMIT;
