-- Revert edumaps:assessor_oficina_proec from pg
BEGIN;

DELETE FROM clean.assessor_apontes WHERE sinal = 'oficina_proec';
ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte', 'prestacao_chegando',
                   'pendencia_fnde', 'natureza_excede', 'programa_elegivel', 'inclusao_sem_recurso', 'adesao_aberta'));

COMMIT;
