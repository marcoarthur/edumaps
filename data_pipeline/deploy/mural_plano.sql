-- Deploy edumaps:mural_plano to pg
-- requires: mural_publico
-- requires: planos_gestao
--
-- #955 (épico #962): ações e metas do plano no Mural. O que só o Mural usa
-- fica aqui, não na ação do plano (o plano não muda):
--   * responsavel_cargo: o cargo ou a função do responsável, que é o que vai
--     a público (MP-04);
--   * mostrar_nome: o gestor escolhe mostrar também o nome, só de servidor no
--     exercício da função (o nome é o "responsável" da ação);
--   * resumo_publico: o resumo curto para a família, opcional.
-- Interna (sem GRANT ao edumaps_leitor; nome em leitor_grants.t).

BEGIN;

CREATE TABLE clean.mural_acao_publica (
  acao_id            bigint      PRIMARY KEY REFERENCES clean.planos_acoes (id) ON DELETE CASCADE,
  responsavel_cargo  text        CHECK (responsavel_cargo IS NULL OR length(btrim(responsavel_cargo)) BETWEEN 2 AND 80),
  mostrar_nome       boolean     NOT NULL DEFAULT false,
  resumo_publico     text        CHECK (resumo_publico IS NULL OR length(btrim(resumo_publico)) BETWEEN 1 AND 280),
  atualizado_em      timestamptz NOT NULL DEFAULT now(),
  CHECK (NOT mostrar_nome OR responsavel_cargo IS NOT NULL)
);

COMMENT ON TABLE clean.mural_acao_publica IS
'#955: o que a ação do plano mostra no Mural Público além dela mesma: o cargo do responsável (no lugar do nome, MP-04), se o nome também aparece (servidor no exercício da função, escolha do gestor) e o resumo público.';

COMMIT;
