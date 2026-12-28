-- Revert edumaps:relatorios_salvos_rede from pg
--
-- Volta o NOT NULL. Os salvos das contas da rede (cod_inep NULL) não cabem
-- na regra antiga e são apagados.

BEGIN;

  DELETE FROM clean.relatorios_salvos WHERE cod_inep IS NULL;
  ALTER TABLE clean.relatorios_salvos ALTER COLUMN cod_inep SET NOT NULL;

  COMMENT ON COLUMN clean.relatorios_salvos.cod_inep IS
    'Escola (INEP) da sessão em que o relatório foi gerado';

COMMIT;
