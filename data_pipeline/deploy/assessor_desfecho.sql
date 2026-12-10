-- Deploy edumaps:assessor_desfecho to pg
-- requires: assessor_apontes

-- #856 (épico #854, AS-01, AS-04): o desfecho do aponte do assessor (virou
-- ação, virou necessidade, dispensado com o motivo), quem e quando; o hash da
-- parte estável dos dados (o desfecho e o envio valem enquanto o dado não
-- muda) e a data em que o aponte foi no resumo diário.

BEGIN;

ALTER TABLE clean.assessor_apontes
  ADD COLUMN desfecho       TEXT CHECK (desfecho IS NULL OR desfecho IN ('virou_acao', 'virou_necessidade', 'dispensado')),
  ADD COLUMN motivo         TEXT CHECK (motivo IS NULL OR length(btrim(motivo)) BETWEEN 1 AND 300),
  ADD COLUMN desfecho_em    TIMESTAMPTZ,
  ADD COLUMN gestor_id      BIGINT REFERENCES clean.gestores (id) ON DELETE SET NULL,
  ADD COLUMN acao_id        BIGINT REFERENCES clean.planos_acoes (id) ON DELETE SET NULL,
  ADD COLUMN necessidade_id BIGINT REFERENCES clean.manutencao_necessidades (id) ON DELETE SET NULL,
  ADD COLUMN dados_sha      TEXT,
  ADD COLUMN notificado_em  TIMESTAMPTZ,
  ADD CONSTRAINT assessor_apontes_desfecho_ck CHECK ((desfecho IS NULL) = (desfecho_em IS NULL)),
  ADD CONSTRAINT assessor_apontes_dispensa_ck CHECK (desfecho IS DISTINCT FROM 'dispensado' OR motivo IS NOT NULL);

COMMENT ON COLUMN clean.assessor_apontes.dados_sha IS
'#856: sha256 da parte estável dos dados do aponte. O desfecho e o notificado_em só valem enquanto ele não muda; dado novo reabre o aponte.';

COMMIT;
