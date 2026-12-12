-- Revert edumaps:ideb_indicador_rendimento from pg

BEGIN;

  ALTER TABLE clean.ideb_notas_escolas DROP COLUMN indicador_rendimento;
  COMMENT ON COLUMN clean.ideb_notas_escolas.aprovacao_si_4 IS 'Indicador de rendimento (0-1) - Taxa de aprovação ajustada';

COMMIT;
