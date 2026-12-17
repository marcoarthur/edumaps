-- Deploy edumaps:pdde_eex_pendencia_idx to pg
-- #948: o PDDE retido da UF (EduMaps::Model::PddePrestacao->_eex_do_ano)
-- procura as escolas com pendência da EEx/EM no texto da prestação de
-- contas. O regex obrigava a ler a tabela inteira (1,3 GB e 1,4 milhão de
-- linhas no LXC) para achar ~1.700 linhas por exercício. O índice parcial
-- tem o MESMO predicado da consulta: mudar o regex no código exige mudar
-- o índice, senão o planner volta ao seq scan.

BEGIN;

CREATE INDEX ix_pdde_fnde_repasse_eex_pend
    ON clean.pdde_fnde_repasse (ano, codigo_inep, carregado_em DESC)
 WHERE pc_texto ~* 'EEx[^|]*h[áa] pend';

COMMENT ON INDEX clean.ix_pdde_fnde_repasse_eex_pend IS
  '#948: escolas com pendência da EEx/EM (PddePrestacao->_eex_do_ano). O predicado é o mesmo da consulta; mudar um exige mudar o outro.';

COMMIT;
