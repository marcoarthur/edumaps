# Reavaliação: P5 confere se a seleção só aponta as redes mais pobres (2026-11-30)

16ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). O achado da anterior (15ª, a fiscalização na
escola) foi entregue: QG-17 → #675 (#676). A rodada foi feita no modo
autônomo autorizado pelo developer em 2026-11-30.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - o quadro "gastam mais e entregam menos" de MT, nas duas etapas, com os
    cortes e o alcance (#671, #672);
  - a tabela e o gráfico da comparação;
  - o INSE das escolas (INEP, última edição), ponderado pelas matrículas.
- **O trabalho que ele faria:** antes de levar a seleção ao colegiado, o
  auditor responde a objeção previsível de um município selecionado: "o
  IDEB é baixo porque atendemos os alunos mais pobres, não porque
  gastamos mal". O próprio quadro diz que "o nível socioeconômico dos
  alunos pesa".
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **O INSE das redes selecionadas:** a tela não mostra o INSE da rede,
   nem no quadro, nem na tabela, nem no gráfico. O auditor calcula o INSE
   médio de cada rede, ponderado pelas matrículas das escolas com INSE. A
   mediana das 135 redes de MT com INSE é 5,01, e o 1º quartil é 4,88.
   - **Anos iniciais:** 3 das 5 redes marcadas estão no 1º quartil:
     Santa Terezinha (4,73), Poconé (4,82) e Porto Alegre do Norte (4,86).
     Santa Cruz do Xingu (5,01) e General Carneiro (5,14) não estão.
   - **Anos finais:** as 3 redes marcadas estão no 1º quartil: Santa
     Terezinha (4,73), Canarana (4,70) e Poconé (4,82).
2. **O peso do INSE:** entre as redes de MT, a correlação entre o INSE e o
   IDEB é de 0,47 nos anos iniciais (133 redes) e de 0,50 nos anos finais
   (51 redes). O critério compara a folha e o IDEB com as redes do mesmo
   porte, mas não com as de INSE parecido. Assim, a seleção tende a apontar
   as redes que atendem os alunos mais pobres.
3. **A cobertura do INSE:** o INSE só existe para as escolas que fizeram o
   SAEB. Em 92 das 141 redes, menos da metade das escolas municipais tem
   INSE. Santa Cruz do Xingu tem INSE em 1 de 3 escolas, e General
   Carneiro, em 1 de 5. O número precisa vir com a cobertura.

## O que funciona para ele

- O quadro já avisa que "o nível socioeconômico dos alunos pesa". O painel
  da rede mostra o INSE escola a escola.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-18 | atrapalha | **A comparação não mostra o nível socioeconômico das redes, e a seleção tende a apontar as mais pobres.** Pedido: <ul><li>o INSE médio da rede (ponderado pelas matrículas das escolas com INSE), com a cobertura ("INSE de 6 de 15 escolas"), na tabela, no quadro e no CSV;</li><li>no quadro, a marca "INSE no 1º quartil da UF" na rede selecionada, com o corte dito;</li><li>uma frase no quadro com quantas das redes marcadas estão no 1º quartil de INSE.</li></ul> | MT 2025: 3 das 5 redes marcadas nos anos iniciais e as 3 dos anos finais estão no 1º quartil de INSE (corte 4,88). Correlação INSE × IDEB de 0,47 e 0,50. INSE em menos da metade das escolas em 92 redes. | P5, P4, P2 |

## Veredito

**Adotaria em piloto** (mantido, orientando produto). O quadro está
completo no método: critério, cortes, alcance e dependência da estimativa.
Falta o dado que responde a primeira objeção de um município selecionado:
o nível socioeconômico (QG-18). Sem ele, o colegiado não distingue a rede
que gasta mal da rede que atende os alunos mais pobres.

## Encaminhamento

Uma issue, aberta no modo autônomo autorizado pelo developer: QG-18 → #677. A
regra da seleção não muda aqui. Mudar o critério para comparar com redes
de INSE parecido é decisão de método, e fica para o developer.

## Andamento

- QG-18 → #677, entregue (#678, 2026-11-30): o INSE de cada rede com a cobertura na tabela e no quadro, a marca do 1º quartil (até 4,88 em MT) e a frase "3 das 5 redes marcadas estão no 1º quartil"; as colunas no CSV. A regra da seleção não muda.
