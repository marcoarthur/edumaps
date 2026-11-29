# Nota técnica 303: quem gasta mais e entrega menos que as semelhantes (#654)

Um PR: #657. Achado QG-07 da décima avaliação da P5 (a seleção das redes de
MT para a fiscalização). Fecha os achados da P5 sobre a comparação das
redes (QG-04 a QG-08).

## O problema

A folha por aluno tinha a referência do porte (#651), e o IDEB não. Para
achar quem "gasta mais e entrega menos que as semelhantes", era preciso
montar a mediana do IDEB de cada porte e cruzar colunas fora da tela.

## Decisões (do developer)

- **O critério:** a folha por aluno acima do 3º quartil das redes do mesmo
  porte na UF e o IDEB, na etapa escolhida, abaixo do 1º quartil delas. Só
  vale em porte com 5 redes ou mais, sem as redes de declaração parcial.
  Segue a lógica da faixa central do gráfico, sem cortes arbitrários. A
  alternativa (10% acima da mediana e 0,3 abaixo) dava 6 redes contra 4.
- **A tela:** um quadro com a lista e o critério, o filtro "só essas", o
  anel no gráfico e a coluna "IDEB vs. mediana do porte". O CSV da tabela,
  como está na tela, entrou junto (detalhe da avaliação).

## Construção

- `_quantil` em Perl, com a mesma interpolação linear do front. Os quartis
  saem por porte, da folha e do IDEB de cada etapa, dentro do cache da UF
  (`_uf`). A marca e a diferença do IDEB são calculadas por etapa na rede, e
  o critério com os quartis dos portes mostrados vai no topo
  (`criterio_gasta`).
- **O CSV** reaproveita `csv`, `baixarCsv` e `comFontes` do ranking: a
  tabela da tela (filtros, busca e ordem), com os avisos, a marca, a
  declaração parcial e as fontes do rodapé.
- **Um defeito achado pelo teste:** com "só essas" ligado, trocar para
  uma etapa sem redes marcadas esvaziava a página inteira. O bloco passou a
  depender das redes da resposta, e o filtro fica sem efeito quando a etapa
  não tem marcadas.
