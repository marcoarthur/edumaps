-- Deploy edumaps:mural_documento to pg
-- requires: mural_publico
-- requires: gestor_documentos
--
-- #956 (épico #962): documentos da escola no Mural (a versão atual). O que só
-- o Mural usa fica aqui, não no documento:
--   * tipo_documento: o PPP, o regimento, um plano… (a ata não: a reunião tem
--     o próprio tipo no Mural);
--   * descricao_publica: a descrição curta para as famílias, opcional;
--   * arquivo_publico: o gestor escolhe publicar também o arquivo da versão
--     atual (o filtro de dados pessoais não lê o arquivo; o gestor confirma
--     que conferiu). Sem isso, vão só o nome, o tipo, a versão e a data.
-- O histórico de versões fica privado. Interna (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_documento_publico (
  documento_id       bigint      PRIMARY KEY REFERENCES clean.escola_documentos (id) ON DELETE CASCADE,
  tipo_documento     text        CHECK (tipo_documento IS NULL OR tipo_documento IN
                                   ('ppp','regimento','plano','calendario','projeto','relatorio','prestacao_contas','outro')),
  descricao_publica  text        CHECK (descricao_publica IS NULL OR length(btrim(descricao_publica)) BETWEEN 1 AND 280),
  arquivo_publico    boolean     NOT NULL DEFAULT false,
  atualizado_em      timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE clean.mural_documento_publico IS
'#956: o que o documento da escola mostra no Mural Público: o tipo (PPP, regimento, plano…), a descrição pública e se o arquivo da versão atual também vai (escolha do gestor, que confirma ter conferido o arquivo).';

COMMIT;
