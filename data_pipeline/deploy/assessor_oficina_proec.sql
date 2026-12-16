-- Deploy edumaps:assessor_oficina_proec to pg
-- #933 (rodada OS): o sinal oficina_proec do assessor (a oficina do Projeto
-- de Formação do PDDE Escola e Comunidade).
BEGIN;

ALTER TABLE clean.assessor_apontes DROP CONSTRAINT assessor_apontes_sinal_check;
ALTER TABLE clean.assessor_apontes ADD CONSTRAINT assessor_apontes_sinal_check
  CHECK (sinal IN ('saldo_parado', 'pdde_sem_registro', 'necessidade_sem_fonte', 'prestacao_chegando',
                   'pendencia_fnde', 'natureza_excede', 'programa_elegivel', 'inclusao_sem_recurso', 'adesao_aberta', 'oficina_proec'));

COMMIT;
