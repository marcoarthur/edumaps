-- Deploy edumaps:relatorios_salvos_rede to pg
-- requires: relatorios_salvos_assistente
--
-- #1092 (RT-03): a conta da rede também salva relatórios do território. Ela
-- não tem escola própria, então o INEP da sessão passa a ser opcional (NULL
-- = salvo pela conta da rede). relatorios_salvos (já deployada) não é editada.

BEGIN;

  ALTER TABLE clean.relatorios_salvos ALTER COLUMN cod_inep DROP NOT NULL;

  COMMENT ON COLUMN clean.relatorios_salvos.cod_inep IS
    'Escola (INEP) da sessão do gestor em que o relatório foi gerado; NULL quando salvo pela conta da rede (#1092)';

COMMIT;
