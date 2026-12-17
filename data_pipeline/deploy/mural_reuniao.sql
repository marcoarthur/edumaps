-- Deploy edumaps:mural_reuniao to pg
-- requires: mural_parceria
-- requires: gestor_reunioes
--
-- #958 (épico #962): as deliberações das reuniões no Mural Público.
-- A ata nunca vai a público (MP-01): é texto livre e cita aluno, família e
-- servidor. A reunião ganha as "deliberações para o Mural", escritas para
-- publicar, e, se houver, a data em que o conselho escolar as aprovou.
-- Interna (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_reuniao_publica (
  reuniao_id           bigint      PRIMARY KEY REFERENCES clean.reunioes (id) ON DELETE CASCADE,
  deliberacoes         text        CHECK (deliberacoes IS NULL OR length(btrim(deliberacoes)) BETWEEN 10 AND 3000),
  conselho_aprovou_em  date,
  atualizado_em        timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE clean.mural_reuniao_publica IS
'#958: o que a reunião mostra no Mural Público: as deliberações escritas para publicar (nunca a ata, MP-01) e a data em que o conselho escolar as aprovou, se houver.';

COMMIT;
