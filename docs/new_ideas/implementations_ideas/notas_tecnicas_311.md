# Nota técnica 311: o alcance da seleção (#672)

Um PR: #674. Achado QG-16 da 14ª avaliação da P5 (o alcance e os cortes
da seleção de MT). Com ele, os dois achados da rodada estão entregues.

## O problema

O quadro "gastam mais e entregam menos" só avalia redes de portes com pelo
menos 5 redes nas duas contas (folha e IDEB da etapa), sem declaração
parcial e com IDEB da rede. A tela não dizia quantas ficavam fora. Nos anos
finais de MT, a regra do porte tira os três maiores portes: 14 redes, com
55% das matrículas municipais.

## Decisões (do developer)

- Uma frase de alcance no quadro, com os motivos e a contagem. Os nomes
  aparecem só no motivo do porte.
- No CSV, uma coluna com o motivo.
- Um motivo por rede, nesta ordem: porte com menos de 5 redes, declaração
  parcial provável, sem IDEB da etapa. Com o porte primeiro, a contagem da
  tela e a do CSV batem, e o porte não avaliado aparece inteiro.

## Construção

- Não houve mudança de código no backend: os `n` de cada porte já vêm em
  `criterio_gasta.portes`.
- Frontend (`comparar.js`):
  - `foraDaAvaliacao`, `alcance`, `textoAlcance` e `textoMotivoFora`;
  - "menos de 1%" em vez de "0%", para não sumir com as redes pequenas.

## MT 2025

| Etapa | Avaliadas | Porte < 5 | Declaração parcial | Sem IDEB |
|---|---|---|---|---|
| Anos iniciais | 130 de 141 (85% das matrículas) | 1 (Cuiabá) | 2 | 8 |
| Anos finais | 45 de 141 (21%) | 14 (55%) | 2 | 80 |

A 14ª avaliação tinha dito 51 avaliadas nos anos finais. Essa conta
incluía as redes com IDEB dos portes não avaliados. O número corrigido é
45, e a avaliação ganhou a nota.
