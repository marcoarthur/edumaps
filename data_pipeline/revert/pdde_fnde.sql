-- Revert edumaps:pdde_fnde from pg

BEGIN;

DELETE FROM analytics.pdde_escola_mes WHERE origem = 'fnde' OR confianca = 'fnde';
ALTER TABLE analytics.pdde_escola_mes DROP COLUMN IF EXISTS fracao;
ALTER TABLE analytics.pdde_escola_mes DROP CONSTRAINT pdde_escola_mes_origem_check;
ALTER TABLE analytics.pdde_escola_mes DROP CONSTRAINT pdde_escola_mes_confianca_check;
ALTER TABLE analytics.pdde_escola_mes
  ADD CONSTRAINT pdde_escola_mes_origem_check CHECK (origem IN ('gestor', 'automatica')),
  ADD CONSTRAINT pdde_escola_mes_confianca_check CHECK (confianca IN ('confirmada', 'alta', 'media'));
DROP TABLE IF EXISTS clean.pdde_fnde_prestacao;
DROP TABLE IF EXISTS clean.pdde_fnde_repasse;

COMMIT;
