-- Deploy edumaps:assessor_inclusao_sem_recurso to pg
-- requires: assessor_programa_elegivel
--
-- #870 (AS-03): o sinal inclusao_sem_recurso do assessor (assessor-v6).

BEGIN;

ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte', 'prestacao_chegando',
                   'pendencia_fnde', 'natureza_excede', 'programa_elegivel', 'inclusao_sem_recurso'));

COMMIT;
