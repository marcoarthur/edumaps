# Reavaliação: P5 confere o alcance e os cortes da seleção de MT (2026-11-30)

14ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). Os dois achados da anterior (13ª, o peso da
estimativa) foram entregues:
- QG-13 → #667 (#669);
- QG-14 → #668 (#670).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - `/municipio/comparar-redes?uf=MT&ano=2025`, nas duas etapas: o quadro
    "gastam mais e entregam menos", com a dependência, o peso, a marca
    frágil (#667) e as redes excluídas pela estimativa (#668);
  - o CSV da comparação;
  - dados locais: 141 de 142 redes com folha.
- **O trabalho que ele faria:** o auditor do TCE-MT anexa a seleção à
  matriz de planejamento da fiscalização. A matriz precisa de duas coisas:
  - o critério com os números, para que outro auditor refaça a seleção;
  - o alcance, isto é, quanto da rede municipal do estado a seleção
    cobriu e quanto ficou sem avaliação.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **Os números do critério:** o quadro diz "folha por aluno acima do 3º
   quartil das redes do mesmo porte e IDEB abaixo do 1º quartil delas".
   Mas os quartis de cada porte não aparecem em lugar nenhum:
   - não estão no quadro;
   - não estão na nota da tabela;
   - não estão no CSV.

   Só as redes excluídas pela estimativa (#668) mostram o corte da folha
   do próprio porte. Para escrever "acima de R$ 9.714 (3º quartil das 30
   redes de 5 a 10 mil habitantes)", o auditor precisa recalcular os
   quartis no CSV. Para isso, precisa saber a regra:
   - interpolação linear;
   - sem as redes de declaração parcial;
   - pelo menos 5 redes no porte.

   E o CSV filtrado ("Mostrar só essas redes") não tem as outras redes do
   porte, então não dá para recalcular a partir dele.
2. **O alcance nos anos iniciais:** o quadro avalia quase toda a UF. Fica
   fora Cuiabá (59.411 matrículas, 13% das municipais), único município
   do porte acima de 500 mil. 8 redes pequenas não têm IDEB da rede.
3. **O alcance nos anos finais:** a regra das 5 redes por porte tira da
   avaliação os três maiores portes. São 14 redes, com 250.076
   matrículas (55% das municipais de MT) e R$ 1,88 bilhão de folha (52%).
   Entre elas, Cuiabá, Várzea Grande, Rondonópolis, Sinop e Cáceres.
   Seis delas têm IDEB dos anos finais e ficam fora só pelo porte:
   - Cuiabá (5,0);
   - Várzea Grande (4,4);
   - Lucas do Rio Verde (5,8);
   - Tangará da Serra (5,1);
   - Cáceres (3,6);
   - Barra do Garças (4,8).

   Ao todo, só 51 das 139 redes entram na avaliação dos anos finais. A
   tela não diz isso. Quando o quadro lista 3 redes, parece que todo o
   estado foi avaliado.

## O que funciona para ele

- A dependência da estimativa, o peso, a marca frágil e as excluídas pela
  estimativa: a seleção explica quem entra e quem sai pela estimativa.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-15 | atrapalha | **Os cortes do critério não aparecem.** Pedido: <ul><li>no quadro, os cortes de cada porte: o número de redes, o 3º quartil da folha por aluno (estimada e declarada) e o 1º quartil do IDEB da etapa;</li><li>a regra do cálculo dita na tela (interpolação linear, sem as de declaração parcial, mínimo de 5 redes);</li><li>no CSV, os cortes do porte em cada linha.</li></ul> | Só as redes excluídas pela estimativa (#668) mostram o corte da folha. O CSV filtrado não tem as outras redes do porte para recalcular. | P5, P4, P6 |
| QG-16 | atrapalha | **O quadro não diz o que ficou sem avaliação.** Pedido: <ul><li>uma frase de alcance no quadro: redes avaliadas, com a parte das matrículas e da folha da UF;</li><li>as que ficaram fora, por motivo: porte com menos de 5 redes (com os nomes), sem IDEB da rede na etapa, declaração parcial provável.</li></ul> | MT 2025, anos finais: 14 redes fora pelo porte, com 55% das matrículas e 52% da folha (Cuiabá, Várzea Grande, Rondonópolis, Sinop, Cáceres...); só 51 de 139 redes avaliadas. Nos anos iniciais, fica fora Cuiabá (13% das matrículas). | P5, P2, P6 |

## Veredito

**Adotaria em piloto** (mantido, orientando produto). A seleção explica
bem a estimativa, mas a matriz de planejamento precisa de mais duas coisas:
- o critério com os números, para outro auditor refazer a seleção (QG-15);
- o alcance, porque nos anos finais metade da rede municipal do estado
  fica sem avaliação sem que a tela diga (QG-16).

Uma seleção que não diz o que deixou de fora não sustenta uma conclusão
sobre o estado.

## Encaminhamento

Duas issues, com a aprovação do developer:
- QG-15 → #671 (os cortes do porte na tela e no CSV);
- QG-16 → #672 (o alcance da seleção).

## Andamento

- QG-15 → #671, entregue (#673, 2026-11-30): a tabela dos cortes de cada porte no quadro (redes na conta, 3º quartil da folha estimada e declarada, 1º quartil do IDEB, "não avaliado" com menos de 5 redes), a regra do cálculo e os cortes no CSV.
- QG-16 → #672, entregue (#674, 2026-11-30): a frase de alcance no quadro e as redes fora por motivo, com os nomes do porte não avaliado; o motivo no CSV.
- **Correção (2026-11-30):** nos anos finais, as redes avaliadas são **45**, não 51. A conta de 51 incluía as redes com IDEB dos portes não avaliados. A frase de alcance da tela usa o número certo.
