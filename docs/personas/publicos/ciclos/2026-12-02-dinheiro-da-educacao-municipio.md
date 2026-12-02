# Ciclo 2026-12-02: o dinheiro da educação do município (2ª leva)

- **Período:** 2026-12-02.
- **Histórias:** a 2ª leva do épico #712: #720 (a execução orçamentária), #721 (os mínimos legais), #722 (a página pública) e #723 (o repasse por aluno e a Amazônia Legal).
- **Engenharia:** nota técnica 322.

## Resumo

O dinheiro da educação do município, numa página pública igual para todo município, com a fonte e a data de cada número:

- **os repasses federais;**
- **o PDDE por rede;**
- **a execução do orçamento por subfunção**, com o alerta de execução baixa ou nula;
- **os mínimos legais declarados** contra o mínimo legal;
- **a folha da rede.**

A comparação de redes ganhou o repasse federal por aluno de todas as redes da UF e a marca da Amazônia Legal.

## P1 — Gestor escolar (diretora de escola municipal)

**Veredito:** adotaria (mantido). **Impacto baixo:** a diretora vê o orçamento da educação do município e o PDDE da rede dela, o que ajuda a entender o contexto. Mas a dor dela (o dinheiro da escola) foi atendida na 1ª leva.

## P2 — Secretaria municipal (secretário de educação)

**Veredito:** adotaria em piloto (mantido). **Impacto alto:** em "O dinheiro da rede", o secretário vê:

- a execução por subfunção, com os alertas;
- os mínimos declarados;
- o ano em curso até o bimestre, para corrigir o rumo antes do fim do exercício;
- a página pública que vai levar ao conselho.

## P3 — Rede privada (mantenedor)

**Veredito:** adotaria (mantido). **Sem impacto:** tudo aqui é orçamento público.

## P4 — Academia (pesquisadora)

**Veredito:** adotaria (mantido). **Impacto médio:**

- o repasse federal por aluno de todas as redes de uma UF, num CSV;
- a Amazônia Legal pela lista do IBGE, com a edição e o sha256;
- os métodos versionados (`execucao-v1`, `minimos-v1`);
- a cobertura do Anexo 14 medida e declarada.

## P5 — Órgãos de controle e conselhos

**Veredito:** adotaria em piloto (mantido; orienta produto). **Impacto alto:** é o público da página pública. O CACS-Fundeb e o tribunal leem num só lugar:

- a execução declarada;
- os mínimos contra o legal;
- o PDDE por rede e a folha;

sempre com o aviso de que não é a auditoria. O "não declarado" mostra quem não informou o indicador.

## P6 — Terceiro setor e jornalismo de dados

**Veredito:** adotaria (mantido). **Impacto alto:**

- a página pública, igual para todo município e citável, com PDF e CSV;
- o repasse federal por aluno com a marca da Amazônia Legal, que é a pauta da desigualdade regional.

## O que este ciclo ensinou

- **Medir a fonte antes de prometer.** A issue pedia o Anexo 08, que não existe na API. O Anexo 14 cobriu em parte, e a lacuna virou uma issue (#739), não um zero na tela.
- **O declarado pode vir errado** (o mínimo de 0,15). O critério tem de ser o legal, fixo e público.
- **A conferência visual pegou o que os testes não pegam:** o CSV que não salvava, a mediana "das 1 redes" e o "de na base".
