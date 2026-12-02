-- Deploy edumaps:siconfi_execucao_educacao to pg
-- requires: siconfi_despesa_dca

BEGIN;

-- #720: a execução orçamentária da educação por subfunção, por ente
-- (município ou estado) e bimestre.
--
-- Fontes (medidas em Taubaté 2024):
--   * RREO Anexo 02 (bimestral; o "RREO Simplificado" no município pequeno):
--     dotação inicial e atualizada, empenhado, liquidado e restos a pagar
--     não processados por subfunção. A subfunção vem só pelo nome; a
--     "FU12 - Demais Subfunções" fecha a soma com o total da Educação.
--   * DCA Anexo I-E (anual): o pago. Só nas linhas do 6º bimestre; sem o
--     DCA, fica nulo (ausência, nunca zero).
--
-- Não mexe em clean.siconfi_despesa (a linha de função que o esforço
-- fiscal usa).
CREATE TABLE clean.siconfi_execucao_educacao (
    ente               TEXT     NOT NULL CHECK (ente ~ '^(\d{2}|\d{7})$'),
    esfera             CHAR(1)  NOT NULL CHECK (esfera IN ('M', 'E')),
    exercicio          SMALLINT NOT NULL,
    bimestre           SMALLINT NOT NULL CHECK (bimestre BETWEEN 1 AND 6),
    subfuncao          SMALLINT NOT NULL,
    nome               TEXT     NOT NULL,
    dotacao_inicial    NUMERIC,
    dotacao_atualizada NUMERIC,
    empenhado          NUMERIC,
    liquidado          NUMERIC,
    pago               NUMERIC,
    rp_nao_processados NUMERIC,
    simplificado       BOOLEAN  NOT NULL DEFAULT false,
    dt_snapshot        DATE     NOT NULL,
    PRIMARY KEY (ente, exercicio, bimestre, subfuncao)
);

COMMENT ON TABLE clean.siconfi_execucao_educacao IS
'#720: execução orçamentária da educação (função 12) por subfunção, ente e bimestre. Dotação, empenhado e liquidado do RREO Anexo 02 (até o bimestre); pago do DCA Anexo I-E, só no 6º bimestre e nulo sem o DCA. subfuncao 0 = total da Educação; 999 = "Demais Subfunções". É a execução declarada ao Tesouro, não a auditoria.';
COMMENT ON COLUMN clean.siconfi_execucao_educacao.ente IS 'IBGE do município (7 dígitos) ou da UF (2 dígitos)';
COMMENT ON COLUMN clean.siconfi_execucao_educacao.pago IS 'Despesas Pagas do DCA Anexo I-E; nulo sem o DCA do exercício (ausência, nunca zero)';
COMMENT ON COLUMN clean.siconfi_execucao_educacao.simplificado IS 'Veio do RREO Simplificado (município pequeno, LRF art. 63)';

GRANT SELECT ON clean.siconfi_execucao_educacao TO edumaps_leitor;

COMMIT;
