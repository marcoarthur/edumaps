-- Deploy edumaps:analytics_contexto_ideb_redes_parcial to pg
-- requires: analytics_contexto_ideb_redes
--
-- #707 (CX-02 da P4, épico #689): a correlação parcial de cada fator
-- controlando o INSE da escola ("além do INSE") na síntese pré-calculada de
-- cada rede (contexto-v3). Recalculada pela task refresh_contexto_ideb_redes.

BEGIN;

ALTER TABLE analytics.contexto_ideb_redes
  ADD COLUMN rho_parcial     NUMERIC,
  ADD COLUMN ic_parcial_inf  NUMERIC,
  ADD COLUMN ic_parcial_sup  NUMERIC,
  ADD COLUMN n_parcial       INTEGER,
  ADD COLUMN tipo_parcial    TEXT;

COMMENT ON COLUMN analytics.contexto_ideb_redes.rho_parcial IS 'Correlação parcial de Spearman do fator com o IDEB, controlando o INSE da escola (#707). NULL para o próprio INSE ou sem o mínimo de escolas.';
COMMENT ON COLUMN analytics.contexto_ideb_redes.tipo_parcial IS 'resiste (o intervalo não cruza o zero, mesmo sinal) | some (cruza o zero) | inverte | nula_antes (a relação simples já era nula) | sem_dado.';

COMMIT;
