# Nota técnica 307: a dependência e o grau da estimativa (#663)

Um PR: #666. Achado QG-11 da 12ª avaliação da P5 (o papel de trabalho de
Poconé).

## O problema

Desde o #658, a seleção "gasta mais e entrega menos" usa a folha
**estimada**. Os meses pela metade e os ausentes entram com o mês típico da
rede. A tela não dizia quais redes só entram por causa da estimativa. Também
tratava igual uma rede com 1 mês estimado e outra com 6. No papel de
trabalho, o auditor precisa escrever de quanto a seleção depende da
estimativa.

## Decisões (do developer)

- **Estimativa frágil:** 4 meses estimados ou mais, um terço do ano.
- A rede frágil **fica no quadro, com a marca**.

## Construção

- `EduMaps::Model::Redes->_uf`:
  - os quartis do porte também saem da folha declarada
    (`quartis{porte}{folha_declarada}`);
  - a marca `gasta_mais_entrega_menos_declarada{etapa}` usa a mesma regra
    sobre a declarada;
  - `estimativa_fragil` vale com `meses_estimados >= $FRAGIL_MIN_MESES` (4);
  - o corte aparece em `criterio_gasta.fragil_min_meses`;
  - `sha256_planilha` sai do manifesto da carga, como no CSV da folha por
    município (#580).
- Na tela:
  - no quadro, para cada rede: "também com a folha declarada", "só com a
    estimada (N meses estimados)" e "estimativa frágil";
  - a marca frágil no aviso da tabela e no gráfico, com entrada na
    legenda;
  - o corte na nota.
- O CSV leva `estimativa_fragil`, `marcada_tambem_declarada_<etapa>` e
  `sha256_planilha`.

## MT 2025 (anos iniciais)

- Poconé e Porto Alegre do Norte entram só pela estimada.
- 24 redes são frágeis, entre elas Santa Cruz do Xingu (5 meses) e General
  Carneiro (4), que estão no quadro.

## Por que comparar com a declarada inteira

A marca da declarada recalcula os quartis sobre a folha declarada. Ela não
compara a declarada de uma rede com o P75 das estimadas. Se comparasse, uma
rede só sairia da seleção por estar abaixo de um corte medido em outra
régua. Com os quartis próprios, "também com a declarada" quer dizer o
seguinte: a rede seria selecionada se ninguém tivesse sido estimado.
