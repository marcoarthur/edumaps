-- Deploy edumaps:analytics_contexto_ideb_redes_no_limite to pg
-- requires: analytics_contexto_ideb_redes_parcial
--
-- #708 (CX-03 da P4, épico #689): a marca "no limite" (uma ponta do intervalo
-- de 95% a menos de 0,03 do zero) do ρ e da parcial, na síntese
-- pré-calculada de cada rede. Recalculada pela task refresh_contexto_ideb_redes.

BEGIN;

ALTER TABLE analytics.contexto_ideb_redes
  ADD COLUMN no_limite         BOOLEAN,
  ADD COLUMN no_limite_parcial BOOLEAN;

COMMENT ON COLUMN analytics.contexto_ideb_redes.no_limite IS 'O intervalo de 95% do ρ encosta no zero (uma ponta a menos de 0,03): o tipo pode mudar com outra reamostragem (#708).';
COMMENT ON COLUMN analytics.contexto_ideb_redes.no_limite_parcial IS 'O intervalo de 95% da parcial encosta no zero (#708).';

COMMIT;
