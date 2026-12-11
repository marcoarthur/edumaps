-- Deploy edumaps:assessor_programa_elegivel to pg
-- requires: norma_trecho_consequencia
--
-- #866 (épico #854): o sinal programa_elegivel do assessor (assessor-v5): os
-- programas do PDDE a que a escola pode aderir.

BEGIN;

ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte',
                   'prestacao_chegando', 'pendencia_fnde', 'natureza_excede', 'programa_elegivel'));

COMMIT;
