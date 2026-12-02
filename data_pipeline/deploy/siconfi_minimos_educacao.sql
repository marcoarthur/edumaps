-- Deploy edumaps:siconfi_minimos_educacao to pg
-- requires: siconfi_execucao_educacao

BEGIN;

-- #721: os mínimos legais da educação declarados no RREO Anexo 14
-- (demonstrativo simplificado), por ente, exercício e bimestre. O Anexo 08
-- (MDE) não está na API do SICONFI (é gerado pelo SIOPE, ver #739).
--
-- Uma linha por indicador consultado:
--   mde           Mínimo anual de 25% das receitas de impostos em MDE
--   fundeb_70     Mínimo anual de 70% do Fundeb na remuneração
--   vaat_infantil 50% da complementação VAAT na educação infantil
--   vaat_capital  15% da complementação VAAT em despesas de capital
-- pct_aplicado nulo = o RREO foi consultado e o indicador NÃO foi declarado
-- (ausência, nunca zero); sem linha = não carregado.
CREATE TABLE clean.siconfi_minimos_educacao (
    ente             TEXT     NOT NULL CHECK (ente ~ '^(\d{2}|\d{7})$'),
    esfera           CHAR(1)  NOT NULL CHECK (esfera IN ('M', 'E')),
    exercicio        SMALLINT NOT NULL,
    bimestre         SMALLINT NOT NULL CHECK (bimestre BETWEEN 1 AND 6),
    indicador        TEXT     NOT NULL CHECK (indicador IN ('mde', 'fundeb_70', 'vaat_infantil', 'vaat_capital')),
    pct_aplicado     NUMERIC,
    valor_apurado    NUMERIC,
    minimo_declarado NUMERIC,
    simplificado     BOOLEAN  NOT NULL DEFAULT false,
    dt_snapshot      DATE     NOT NULL,
    PRIMARY KEY (ente, exercicio, bimestre, indicador)
);

COMMENT ON TABLE clean.siconfi_minimos_educacao IS
'#721: mínimos legais da educação declarados no RREO Anexo 14 (SICONFI), por ente e bimestre. pct_aplicado nulo = consultado e não declarado; sem linha = não carregado. O mínimo legal é fixo (25/70/50/15); minimo_declarado é o que o ente informou (pode vir errado, ex.: 0,15). É o declarado, não a verificação legal.';
COMMENT ON COLUMN clean.siconfi_minimos_educacao.pct_aplicado IS '% Aplicado Até o Bimestre (Anexo 14); nulo = não declarado';
COMMENT ON COLUMN clean.siconfi_minimos_educacao.minimo_declarado IS '% Mínimo a Aplicar no Exercício, como o ente declarou (não usado no alerta)';

GRANT SELECT ON clean.siconfi_minimos_educacao TO edumaps_leitor;

COMMIT;
