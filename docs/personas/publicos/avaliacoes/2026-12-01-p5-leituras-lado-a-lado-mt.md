# Reavaliação: P5 escolhe as redes de MT a fiscalizar com as quatro leituras (2026-12-01)

20ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). Os achados da anterior (19ª) foram entregues:
QG-21 → #683 (#685) e QG-22 → #684 (#686).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:** o quadro "gastam mais e entregam menos" de MT nos anos
  iniciais, depois do #684. Cada rede marcada agora traz cinco linhas:
  - o IDEB e a folha contra a mediana do porte;
  - de quantas escolas vem o IDEB;
  - as edições anteriores do IDEB;
  - o INSE;
  - a dependência da folha estimada e do INSE parecido.
- **O trabalho que ele faria:** propor ao colegiado do TCE-MT duas redes
  para a fiscalização em loco no próximo plano anual. O colegiado quer saber
  quais redes ficam marcadas pelo maior número de leituras.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **O resumo do topo** traz duas listas que quase não se cruzam:
   - **o núcleo** (resistem à folha declarada e ao INSE parecido): Santa Cruz
     do Xingu, Santa Terezinha e General Carneiro;
   - **as persistentes** (abaixo em todas as edições anteriores
     comparáveis): Santa Terezinha, Porto Alegre do Norte e Poconé.

   Só Santa Terezinha está nas duas. O resumo chama de núcleo as redes que
   resistem a duas das leituras, mas a tela tem quatro.
2. **A conta à mão.** Ele leu as cinco linhas de cada rede e montou no
   papel de trabalho uma tabela das quatro leituras:

   | Rede | Folha declarada | INSE parecido | Edições anteriores | IDEB de mais de uma escola | Resiste a |
   |---|---|---|---|---|---|
   | Santa Terezinha | sim | sim | sim | não | 3 de 4 |
   | Poconé | não | sim | sim | sim | 3 de 4 |
   | Santa Cruz do Xingu | sim | sim | não | não | 2 de 4 |
   | General Carneiro | sim | sim | não | não | 2 de 4 |
   | Porto Alegre do Norte | não | não | sim | sim | 2 de 4 |

   Nenhuma rede resiste às quatro. As duas que resistem a mais leituras são
   Santa Terezinha e Poconé. Poconé fica fora do "núcleo" do resumo, e duas
   redes do núcleo resistem a só 2 de 4.
3. **O que levar ao colegiado.** Na tela, a ordem das redes é a da folha
   por aluno, e cada leitura está numa frase diferente. Para defender a
   escolha de duas redes, ele precisa da tabela acima. Hoje ela não existe
   na tela nem no CSV, onde as leituras estão em colunas espalhadas.

## O que funciona para ele

- Cada leitura tem a regra no método, e cada rede diz o resultado dela.
- O "IDEB de uma escola" e as edições anteriores (#683, #684) responderam
  a pergunta da rodada anterior.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-23 | atrapalha | **As leituras de sensibilidade não aparecem lado a lado, e o resumo chama de núcleo duas de quatro.** Pedido: <ul><li>no quadro, uma tabela das redes marcadas com uma coluna por leitura (folha declarada, INSE parecido, edições anteriores, IDEB de mais de uma escola), com "sim", "não" ou "sem leitura", e a contagem "resiste a N de M";</li><li>a tabela ordenada pela contagem;</li><li>no resumo, em vez do núcleo de duas leituras, as redes que resistem a mais leituras ("Santa Terezinha e Poconé resistem a 3 de 4; nenhuma às quatro");</li><li>no CSV, a coluna da contagem.</li></ul> A regra da seleção não muda. Qual leitura entra na regra é uma decisão de método, à parte. | MT 2025, anos iniciais: o núcleo do resumo (Santa Cruz do Xingu, Santa Terezinha, General Carneiro) e as persistentes (Santa Terezinha, Porto Alegre do Norte, Poconé) só se cruzam em Santa Terezinha; pela contagem, Santa Terezinha e Poconé resistem a 3 de 4, e nenhuma às quatro. | P5, P2, P6 |

## Veredito

**Adotaria em piloto** (mantido, orientando produto). As leituras estão
todas na tela, mas cada uma numa frase. O colegiado decide por comparação,
e o resumo privilegia duas leituras sem dizer por quê (QG-23).

A pergunta de fundo é de método e cabe ao developer: qual leitura, se
alguma, entra na regra da seleção. A tabela do QG-23 não depende dessa
decisão e ajuda a tomá-la.

## Encaminhamento

Uma issue, aberta com a aprovação do developer: QG-23 → #687.

## Andamento

- QG-23 → #687, entregue (#688, 2026-12-01): a tabela "As leituras de cada rede marcada" com "resiste a N de M", o resumo "resistem a mais leituras: Santa Terezinha e Poconé (3 de 4); nenhuma às quatro" e a coluna da contagem no CSV.
