-- Deploy edumaps:assessor_visto to pg
-- requires: assessor_desfecho

-- #859 (épico #854, AS-06): quando a escola viu o aponte (no painel ou no
-- resumo diário). A rede distingue "sem resposta" (a escola viu e não deu
-- desfecho) de "a escola ainda não viu". Zera quando o dado muda.

BEGIN;

ALTER TABLE clean.assessor_apontes ADD COLUMN visto_em TIMESTAMPTZ;

COMMIT;
