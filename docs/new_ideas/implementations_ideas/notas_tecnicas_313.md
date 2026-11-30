# Nota técnica 313: o INSE das redes na comparação (#677)

Um PR: #678. Achado QG-18 da 16ª avaliação da P5 (a seleção e o nível
socioeconômico das redes). Ciclo feito no modo autônomo autorizado pelo
developer.

## O problema

A comparação não mostrava o nível socioeconômico (INSE) das redes, embora
o quadro avise que ele pesa. Em MT 2025, 3 das 5 redes marcadas nos anos
iniciais e as 3 dos anos finais estão no 1º quartil de INSE da UF. Entre
as redes, a correlação entre INSE e IDEB é de 0,47 e de 0,50. A primeira
objeção de um município selecionado ("atendemos os mais pobres") não tinha
resposta na tela.

## Decisões (recomendadas, modo autônomo)

- **INSE da rede:** a média do `media_inse` das escolas municipais (a
  edição mais recente de cada uma), ponderada pelas matrículas do Censo, só
  nas escolas com INSE. A cobertura vai sempre junto, porque o INSE só
  existe para as escolas do SAEB: em 92 das 141 redes, menos da metade
  das escolas tem INSE.
- **Marca:** o 1º quartil das redes da UF com INSE, com interpolação
  linear, como os outros quartis.
- **A regra da seleção não muda.** Comparar com redes de INSE parecido
  é decisão de método, e fica para o developer.

## Construção

- `_uf`: uma consulta por UF devolve o INSE ponderado e a cobertura; o
  quartil sai das redes com folha. O resultado vai em `inse` por rede e em
  `criterio_inse` no topo.
- Frontend:
  - `textoInse`, `inseBaixo`, `textoInseQuadro` e `fraseInseMarcadas`;
  - a coluna ordenável;
  - o INSE no quadro e nas excluídas;
  - as colunas do CSV.
- A célula "Nenhuma rede com esta busca" ocupava 9 colunas e a tabela tem
  11. Corrigido junto.
