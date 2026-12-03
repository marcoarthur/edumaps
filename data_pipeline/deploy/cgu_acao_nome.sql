-- Deploy edumaps:cgu_acao_nome to pg
-- requires: transferencia_educ

BEGIN;

-- #744 (DM-02): o nome oficial de cada ação orçamentária da função Educação,
-- como vem na coluna "NOME AÇÃO" das transferências da CGU. A carga da CGU
-- registra cada ação que vê; a tela usa o nome para as ações sem rótulo
-- próprio (ex.: a 00VI de 2024), no lugar do código interno ACAO_XXXX.
CREATE TABLE clean.cgu_acao_nome (
    acao      TEXT NOT NULL PRIMARY KEY,
    nome_acao TEXT NOT NULL,
    programa  TEXT NOT NULL,
    visto_em  DATE NOT NULL
);
COMMENT ON TABLE clean.cgu_acao_nome IS
'#744: nome oficial (CGU, coluna NOME AÇÃO) de cada ação da função 12 vista na carga das transferências; programa = o código interno em clean.transferencia_educ.';

GRANT SELECT ON clean.cgu_acao_nome TO edumaps_leitor;

COMMIT;
