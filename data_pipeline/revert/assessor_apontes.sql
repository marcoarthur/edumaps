-- Revert edumaps:assessor_apontes from pg

BEGIN;

DROP TABLE IF EXISTS clean.assessor_apontes;

COMMIT;
