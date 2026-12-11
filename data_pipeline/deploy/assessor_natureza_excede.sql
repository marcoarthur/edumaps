-- Deploy edumaps:assessor_natureza_excede to pg
-- requires: pdde_fnde_repasse_inep_idx
--
-- #867 (épico #854): o sinal natureza_excede do assessor (assessor-v3). O
-- plano usa mais custeio ou mais capital do PDDE do que a escola recebeu
-- naquela categoria no ano.

BEGIN;

ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte',
                   'prestacao_chegando', 'pendencia_fnde', 'natureza_excede'));

COMMIT;
