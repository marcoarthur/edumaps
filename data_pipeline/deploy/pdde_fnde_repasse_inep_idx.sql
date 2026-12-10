-- Deploy edumaps:pdde_fnde_repasse_inep_idx to pg
-- requires: assessor_visto

-- #859: o índice por escola do PDDE Info. A leitura por escola (a pendência,
-- o último ano, as destinações) varria o índice único (ano, codigo_inep,
-- destinacao): ~60 ms por escola, 17 s na visão da rede com 127 escolas. O
-- índice que havia por escola é parcial (só as linhas com CNPJ da UEx).

BEGIN;

CREATE INDEX IF NOT EXISTS ix_pdde_fnde_repasse_inep_ano ON clean.pdde_fnde_repasse (codigo_inep, ano DESC);

COMMIT;
