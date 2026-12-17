-- Deploy edumaps:mural_pdde to pg
-- requires: mural_consulta
--
-- #960 (épico #962): o demonstrativo do PDDE no Mural Público, por exercício
-- (a versão digital do demonstrativo que a UEx afixa na escola, Res. CD/FNDE
-- 15/2021, art. 6º, IV, "f"). O recebido é o dado oficial do FNDE
-- (clean.pdde_fnde_repasse); o gasto, o executado autodeclarado no plano de
-- gestão. Aqui só a nota opcional do gestor por exercício. Nunca a lista de
-- bens. Interna (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_pdde_publico (
  cod_inep       bigint      NOT NULL,
  ano            integer     NOT NULL CHECK (ano BETWEEN 2000 AND 2100),
  nota           text        CHECK (nota IS NULL OR length(btrim(nota)) BETWEEN 10 AND 500),
  atualizado_em  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (cod_inep, ano)
);

COMMENT ON TABLE clean.mural_pdde_publico IS
'#960: a nota do gestor no demonstrativo do PDDE de um exercício no Mural Público. O recebido vem do FNDE e o gasto do plano de gestão; nunca a lista de bens.';

COMMIT;
