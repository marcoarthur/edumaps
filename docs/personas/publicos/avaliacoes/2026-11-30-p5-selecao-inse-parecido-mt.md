# Reavaliação: P5 testa a seleção contra redes de INSE parecido (2026-11-30)

17ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). O achado da anterior (16ª, o INSE das redes) foi
entregue: QG-18 → #677 (#678). A rodada foi feita no modo autônomo
autorizado pelo developer em 2026-11-30.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** o quadro "gastam mais e entregam menos" de MT, agora com o
  INSE de cada rede e a frase das marcadas no 1º quartil (#677).
- **O trabalho que ele faria:** o quadro mostra que 3 das 5 redes marcadas
  nos anos iniciais atendem os alunos mais pobres da UF. O colegiado vai
  perguntar se a seleção se mantém quando cada rede é comparada com redes
  de nível socioeconômico parecido, e não só do mesmo porte. Para
  responder, o auditor refaz o critério dentro de cada porte, separando as
  redes com INSE até a mediana da UF (5,01) das redes acima dela.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **Anos iniciais:** com porte e metade de INSE, o mesmo critério marca 8
   redes:
   - **4 das 5 atuais continuam:** Santa Cruz do Xingu, Santa Terezinha,
     General Carneiro e Poconé;
   - **sai** Porto Alegre do Norte;
   - **entram** Diamantino, São José do Xingu, Juscimeira e Nova Mutum.

   8 redes ficam em grupos com menos de 5 redes.
2. **Anos finais:** continuam Santa Terezinha e Canarana; Poconé sai. Com
   poucas redes com IDEB dos anos finais, 75 redes ficam em grupos com
   menos de 5.
3. **O que o colegiado precisa:** saber, rede a rede, se a seleção resiste
   à comparação com redes de INSE parecido, como já sabe se ela resiste à
   folha declarada (#663) e quem sai pela estimativa (#668). A tela não faz
   essa conta, e refazê-la pelo CSV exige recalcular os quartis em 13
   grupos.

## O que funciona para ele

- O INSE de cada rede, com a cobertura e a marca, já está na tela (#677).

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-19 | atrapalha | **A tela não diz se a seleção resiste à comparação com redes de INSE parecido.** Pedido: <ul><li>em cada rede marcada, "também entre as de INSE parecido" ou "não entre as de INSE parecido", como a dependência da estimativa (#663);</li><li>à parte, as redes que só seriam marcadas na comparação com INSE parecido;</li><li>o grupo dito: o mesmo porte e a mesma metade do INSE da UF (até a mediana ou acima), com o mínimo de 5 redes;</li><li>no CSV, a coluna da marca com INSE parecido.</li></ul> A regra principal da seleção não muda. | MT 2025, anos iniciais: 4 das 5 marcadas continuam; Porto Alegre do Norte sai; entram Diamantino, São José do Xingu, Juscimeira e Nova Mutum. Anos finais: Poconé sai. | P5, P4, P2 |

## Veredito

**Adotaria em piloto** (mantido, orientando produto). Com a resistência ao
INSE na tela (QG-19), o quadro responde as três objeções previsíveis de um
município selecionado:
- a estimativa da folha (#663, #667, #668);
- o porte e os cortes (#671, #672);
- o nível socioeconômico (#677 e este achado).

## Encaminhamento

Uma issue, aberta no modo autônomo autorizado pelo developer: QG-19 → #679. A
regra principal não muda. A comparação com INSE parecido entra como
leitura de sensibilidade, do mesmo jeito que a folha declarada.

## Andamento

- QG-19 → #679, entregue (#680, 2026-11-30): "também entre as de INSE parecido" ou "não entre" na dependência de cada marcada, a lista das que só entrariam nessa comparação e a coluna no CSV; a regra principal não muda.
