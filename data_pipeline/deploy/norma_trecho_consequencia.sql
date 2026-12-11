-- Deploy edumaps:norma_trecho_consequencia to pg
-- requires: assessor_natureza_excede
--
-- #868 (épico #854): a marca curada `consequencia:` do manifesto das normas
-- do PDDE: o dispositivo que diz o que acontece quando a prestação de contas
-- falta ou tem pendência (a notificação, a suspensão, a devolução). O
-- assessor cita esses trechos nos apontes de pendência e de prazo.

BEGIN;

ALTER TABLE clean.norma_trecho ADD COLUMN consequencia boolean NOT NULL DEFAULT false;

COMMENT ON COLUMN clean.norma_trecho.consequencia IS
  'Marca curada no manifesto (consequencia:): o dispositivo diz a consequência da falta ou da pendência na prestação de contas (#868).';

COMMIT;
