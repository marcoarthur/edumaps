-- Revert edumaps:analytics_escola_territorio from pg

BEGIN;

DROP FUNCTION IF EXISTS analytics.refresh_escola_territorio(integer, text, bigint[]);
DROP TABLE IF EXISTS analytics.escola_territorio;

COMMIT;
