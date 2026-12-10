-- Revert edumaps:assessor_desfecho from pg

BEGIN;

ALTER TABLE clean.assessor_apontes
  DROP CONSTRAINT IF EXISTS assessor_apontes_dispensa_ck,
  DROP CONSTRAINT IF EXISTS assessor_apontes_desfecho_ck,
  DROP COLUMN IF EXISTS notificado_em,
  DROP COLUMN IF EXISTS dados_sha,
  DROP COLUMN IF EXISTS necessidade_id,
  DROP COLUMN IF EXISTS acao_id,
  DROP COLUMN IF EXISTS gestor_id,
  DROP COLUMN IF EXISTS desfecho_em,
  DROP COLUMN IF EXISTS motivo,
  DROP COLUMN IF EXISTS desfecho;

COMMIT;
