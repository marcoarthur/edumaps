# Nota técnica 310: os cortes de cada porte no quadro e no CSV (#671)

Um PR: #673. Achado QG-15 da 14ª avaliação da P5 (o alcance e os cortes
da seleção de MT).

## O problema

O quadro "gastam mais e entregam menos" dizia o critério só em palavras:
3º quartil da folha do porte e 1º quartil do IDEB. Os valores dos quartis
não estavam na tela nem no CSV. A matriz de planejamento precisa do
critério em números, para que outro auditor refaça a seleção. O CSV
filtrado não tinha as outras redes do porte, então não dava para
recalcular os quartis a partir dele.

## Decisões (do developer)

- Na tela, uma tabela compacta de portes dentro do quadro.
- No CSV, os cortes do porte em cada linha. O arquivo continua uma tabela
  só.

## Construção

- Não houve mudança de código no backend: `criterio_gasta.portes` já trazia
  `n`, `p25`, `med` e `p75` da folha estimada, da declarada e do IDEB por
  etapa. Um teste Perl confere que o 3º quartil publicado é o das redes do
  porte, sem as de declaração parcial.
- Frontend (`comparar.js`):
  - `cortesPorte`, `linhasCortes` e `textoRegraCortes`;
  - `brlCorte` e `idebCorte`: o corte como foi calculado, com centavos e
    duas casas no IDEB, para que o arredondamento não confunda a rede que
    fica no limite;
  - a frase das excluídas (#668) usa o mesmo formato da tabela.
- O porte com menos de 5 redes na conta da folha ou do IDEB aparece como
  "não avaliado". É o gancho para o alcance da seleção (#672).

## Nota

Uma rodada do vitest disparada no diretório errado gravou
`frontend/.vitest.log`, fora do `.gitignore` de `frontend/edumaps`, e o
arquivo entrou no PR. Ele foi removido no commit de fechamento. Antes de
commitar, confira o `git status` dos arquivos não rastreados.
