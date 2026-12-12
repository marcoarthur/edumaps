# Onde o IDEB perde: aprendizado e fluxo (`ideb-decomposto-v1`)

**Versão**: `ideb-decomposto-v1` (2026-12-12). Issue #871, épico #689. Código: `EduMaps::Model::IdebDecomposto`.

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
