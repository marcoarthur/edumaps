-- Deploy edumaps:mural_consulta to pg
-- requires: mural_reuniao
-- requires: gestor_respostas
--
-- #959 (épico #962): o resultado agregado das pesquisas no Mural Público,
-- como "Consulta". As regras de divulgação (mínimo de 10 respostas, opção com
-- menos de 3 vai para "outras", resposta livre nunca, MP-03) ficam no modelo
-- (EduMaps::Model::Mural::Consulta). Aqui só o que o Mural usa além da
-- pesquisa: a metodologia breve, escrita pelo gestor (sem ela, vai o texto
-- padrão). Interna (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_consulta_publica (
  pesquisa_id    bigint      PRIMARY KEY REFERENCES clean.gestor_pesquisas (id) ON DELETE CASCADE,
  metodologia    text        CHECK (metodologia IS NULL OR length(btrim(metodologia)) BETWEEN 10 AND 400),
  atualizado_em  timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE clean.mural_consulta_publica IS
'#959: a metodologia breve que a consulta (pesquisa) mostra no Mural Público. O resultado é sempre agregado; as respostas livres nunca vão.';

COMMIT;
