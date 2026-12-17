-- Deploy edumaps:mural_parceria to pg
-- requires: mural_documento
-- requires: relacoes_escolar
--
-- #957 (épico #962): parcerias no Mural Público e a contestação (MP-07).
--
-- mural_parceria_publica: o que só o Mural usa da relação institucional (a
-- base legal, texto livre). Só entidade com CNPJ válido publica (MP-02); a
-- regra está no modelo (EduMaps::Model::Mural::Parceria).
--
-- mural_contestacoes: "contestar esta informação", sem login, na página
-- pública. Quem responde é o gestor da escola (decisão do developer). O texto
-- de quem contesta fica interno (a página mostra só que foi contestada, a data
-- e a resposta da escola); origem_hash é o HMAC do IP, para o limite de envios,
-- sem guardar o IP. Internas (sem GRANT ao edumaps_leitor).

BEGIN;

CREATE TABLE clean.mural_parceria_publica (
  relacao_id     bigint      PRIMARY KEY REFERENCES clean.relacoes (id) ON DELETE CASCADE,
  base_legal     text        CHECK (base_legal IS NULL OR length(btrim(base_legal)) BETWEEN 2 AND 200),
  atualizado_em  timestamptz NOT NULL DEFAULT now()
);

COMMENT ON TABLE clean.mural_parceria_publica IS
'#957: o que a relação institucional mostra no Mural além dela mesma: a base legal (texto livre, ex. "Lei 13.019/2014, termo de colaboração").';

CREATE TABLE clean.mural_contestacoes (
  id             bigserial   PRIMARY KEY,
  entrada_id     bigint      NOT NULL REFERENCES clean.mural_entradas (id) ON DELETE CASCADE,
  texto          text        NOT NULL CHECK (length(btrim(texto)) BETWEEN 20 AND 1000),
  origem_hash    text        NOT NULL,
  criada_em      timestamptz NOT NULL DEFAULT now(),
  resposta       text        CHECK (resposta IS NULL OR length(btrim(resposta)) BETWEEN 5 AND 1000),
  respondida_em  timestamptz,
  respondida_por bigint      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  CHECK ((resposta IS NULL) = (respondida_em IS NULL))
);

CREATE INDEX mural_contestacoes_entrada ON clean.mural_contestacoes (entrada_id, criada_em);
CREATE INDEX mural_contestacoes_origem  ON clean.mural_contestacoes (origem_hash, criada_em);

COMMENT ON TABLE clean.mural_contestacoes IS
'#957 (MP-07): a contestação de uma entrada do Mural (parceria), feita sem login. O texto é interno (o gestor lê); a página pública mostra a data, a resposta da escola ou, sem resposta no prazo, "contestada". origem_hash: HMAC do IP, só para limitar envios.';

COMMIT;
