-- Revert edumaps:assessor_visto from pg

BEGIN;

ALTER TABLE clean.assessor_apontes DROP COLUMN IF EXISTS visto_em;

COMMIT;
