-- Deploy edumaps:formacoes_gestao_indicacoes to pg
-- requires: formacoes_gestao
--
-- #1003 (rodada GM, GM-06): "a minha rede reconhece este curso?". A conta de
-- rede indica às suas escolas uma oferta nacional ou da UF da trilha, com a
-- data. É um fato declarado pela rede, sem efeito de carreira: não diz que o
-- curso conta para a progressão. Remover a oferta remove a indicação.

BEGIN;

CREATE TABLE clean.formacoes_gestao_indicacoes (
  formacao_id     BIGINT      NOT NULL REFERENCES clean.formacoes_gestao (id) ON DELETE CASCADE,
  tp_dependencia  SMALLINT    NOT NULL CHECK (tp_dependencia IN (1, 2, 3)),
  co_municipio    INTEGER     NOT NULL,
  indicada_em     DATE        NOT NULL DEFAULT current_date,
  definido_por    BIGINT      REFERENCES clean.gestores (id) ON DELETE SET NULL,
  PRIMARY KEY (formacao_id, tp_dependencia, co_municipio)
);
CREATE INDEX formacoes_gestao_indicacoes_rede_idx ON clean.formacoes_gestao_indicacoes (tp_dependencia, co_municipio);
COMMENT ON TABLE clean.formacoes_gestao_indicacoes IS
'#1003: as ofertas nacionais ou da UF da trilha de formação que a rede indica às suas escolas, com a data. Sem efeito de carreira. Interna (sem GRANT ao leitor), como a clean.formacoes_gestao.';

COMMIT;
