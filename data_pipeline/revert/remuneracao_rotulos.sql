-- Revert edumaps:remuneracao_rotulos from pg
--
-- O texto anterior era o defeito (#1026): reverter só tira a função.

BEGIN;
DROP FUNCTION IF EXISTS clean.corrige_rotulos_remuneracao(text);
COMMIT;
