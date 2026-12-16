# Onde o IDEB perde: aprendizado e fluxo (`ideb-decomposto-v2`)

**Versão**: `ideb-decomposto-v2` (2026-12-16). Histórico:

| Versão | Data | O que mudou |
|---|---|---|
| `ideb-decomposto-v2` | 2026-12-16 | A série da rede usa N, P e o IDEB oficiais da rede (INEP, `clean.ideb_redes`), e não a escola mediana de cada edição (#928). |
| `ideb-decomposto-v1` | 2026-12-12 | IDEB = N × P por escola, o caso (aprendizado, fluxo, os dois), a série das medianas da rede e o fluxo entre as redes. |

Issues #871 (a escola), #880 (a rede), #881 (a série) e #882 (entre as redes), épico #689. Código: `EduMaps::Model::IdebDecomposto`.

## A pergunta

"Aprovo 98,6% e o meu IDEB é 4,5": o diretor não vê onde o IDEB perde. O painel da escola passa a separar as duas partes do índice.

## O método

O IDEB é o produto de duas partes (Fernandes, 2007, *Índice de Desenvolvimento da Educação Básica (Ideb)*, INEP, Texto para Discussão nº 26):
- **N**, a nota padronizada do SAEB, de 0 a 10 (o aprendizado; `nota_media`);
- **P**, o indicador de rendimento, de 0 a 1 (o fluxo; `indicador_rendimento`). Ele cai com a reprovação e o abandono.

IDEB = N × P. Sem reprovação nem abandono (P = 1), o IDEB seria N, então **o fluxo tira N × (1 − P)**.

Por etapa, na última edição com IDEB observado, o painel mostra:
- N, P e o IDEB;
- a **mediana do município**: N e P das escolas da mesma rede, etapa e edição, com pelo menos 3 escolas;
- as **escolas semelhantes** do painel, na mesma etapa e edição.

## O caso

| Caso | Quando |
|---|---|
| o aprendizado | o fluxo tira menos de 0,3 ponto: quase todos são aprovados, e o IDEB é quase todo aprendizado |
| o fluxo | o fluxo tira 0,3 ponto ou mais, e N está na mediana do município ou acima (ou não há a mediana) |
| os dois | o fluxo tira 0,3 ponto ou mais, e N está abaixo da mediana do município |

Sem o SAEB da escola na edição (sem N), o painel não decompõe: diz que falta e mostra o P. É o caso da EMEF da consulta nos anos finais de 2023.

## Os dados

O P vem dos mesmos arquivos do INEP da carga do IDEB (`VL_INDICADOR_REND_<ano>`, change `ideb_indicador_rendimento`), sem download novo. Na base local, todo IDEB observado tem o P.

**N × P bate com o IDEB publicado:** a diferença fica em até 0,06 em todas as 705 mil linhas com as três medidas. A folga vem da N guardada com duas casas; em 2,5% das linhas, o arredondamento para uma casa difere em 0,1. O `t/02-models/ideb_decomposto.t` confere isso na base.

## O exemplo

EMEF da consulta (INEP 35053454), anos iniciais, 2023:
- N = 4,53 e P = 0,99, com IDEB 4,5;
- o fluxo tira 0,1 ponto;
- a mediana das 456 escolas municipais de São Paulo é N = 5,67.

O caso é **o aprendizado**.

## Na rede (#880)

Na página do contexto do IDEB, a mesma conta para cada escola da rede (as
escolas do município da rede pedida), na última edição com o IDEB decomposto
da rede. A mediana que separa "o fluxo" de "os dois" é a mediana de N das
escolas da rede na edição, a mesma do painel da escola. A lista vai do
fluxo que mais tira ao que menos tira; as escolas sem a nota do SAEB são
contadas à parte.

## A série (#881)

A série mostra N e P de cada edição: na escola, por etapa; na rede, desde a
v2 (#928), N, P e o IDEB **da rede** como o INEP divulga, nas edições em que
os três estão publicados. A frase separa a variação
do IDEB entre a nota e o rendimento pela conta exata do produto:

N1·P1 − N0·P0 = ΔN·(P0 + P1)/2 + ΔP·(N0 + N1)/2.

**Por que a v2.** Na v1, a série da rede era a da escola mediana de cada
edição. Na rodada CR (2026-12-16), nas redes municipais dos anos iniciais, de
2023 a 2025, a escola mediana ia para o lado oposto ao do IDEB oficial da
rede em 383 de 2.870 redes, e trocava a explicação (nota × rendimento) em
405. Com N e P oficiais, a série conta a mesma história que a comparação
das redes.

**A reserva (a escola mediana).** Onde o INEP não divulga a rede (nenhuma
edição com N, P e IDEB), a série volta a ser a das medianas, marcada com
`origem = mediana_escolas`, e a tela diz isso no título e na fonte. O
número de escolas com IDEB muda muito por edição, porque depende da
participação no SAEB (na rede municipal de SP, anos finais: 537, 83, 431, 174
e 330 escolas de 2015 a 2023, como no CSV do INEP). Quando a maior contagem
passa de 1,5 vez a menor, a tela avisa que as medianas não comparam sempre as
mesmas escolas.

A base de análise ganhou a coluna `rendimento_<etapa>` (P). A descrição de
`aprovacao_<etapa>` passou a dizer o que ela é, a taxa de aprovação da etapa
em %, e não mais "indicador de rendimento".

## Entre as redes (#882)

As redes municipais da UF ou do país, na última edição da etapa, com 15
escolas ou mais com IDEB, ordenadas pelo quanto o fluxo tira do IDEB da
escola mediana: a mediana de N × (1 − P) das escolas. A rede em que essa
mediana é 0,5 ponto ou mais fica marcada. Anos finais, 2023: 42 das 192
redes. A ordem é descritiva: o fluxo depende também da rede (a política de
aprovação, o transporte, a distorção idade-série).
