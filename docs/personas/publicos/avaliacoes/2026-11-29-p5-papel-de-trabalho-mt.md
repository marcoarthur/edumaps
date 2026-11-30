# Reavaliação: P5 leva a seleção de MT ao papel de trabalho (2026-11-29)

Décima primeira rodada da P5 (órgãos de controle e conselhos), orientando
produto (linha institucional). A anterior (décima, a seleção das redes de
MT para a fiscalização) teve QG-07 → #654 (#657) e QG-08 → #655 (#656)
entregues. Com elas, a série da comparação das redes (QG-04 a QG-08) ficou
completa.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - `/municipio/comparar-redes?uf=MT&ano=2025`, com o quadro "gastam mais e entregam menos";
  - os painéis de folha e Fundeb das redes marcadas (Santa Terezinha, Santa Cruz do Xingu, General Carneiro, São José do Xingu);
  - dados locais, com 141 de 142 redes com folha.
- **O trabalho que ele faria:** o auditor do TCE-MT leva as redes do quadro
  ao papel de trabalho. Para cada uma, abre o painel da rede, confere os
  números e junta a evidência.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **A seleção:** o quadro lista 4 redes nos anos iniciais (Santa Cruz do
   Xingu, Santa Terezinha, General Carneiro, São José do Xingu), com o
   critério em frase. O CSV leva a tabela.
2. **O painel de cada rede:** de Santa Terezinha, o quadro diz R$ 10.890
   por aluno. O painel, aberto pelo link, mostra a folha por aluno entre as
   escolas com mediana de R$ 15.613. São duas contas diferentes:
   - na comparação, a folha inteira declarada sobre as matrículas;
   - no painel, a folha de cada escola só nos meses completos, levada a 12
     meses.

   Nenhuma das duas telas diz que a outra existe, nem por que o número
   difere. No papel de trabalho, o auditor fica com dois "folha por aluno"
   para a mesma rede.
3. **Os meses pela metade:** três das quatro redes marcadas têm meses pela
   metade (Santa Cruz do Xingu tem 5, General Carneiro 4, Santa Terezinha
   3). A comparação avisa, linha a linha, que a folha por aluno "fica abaixo
   da real". Mas as medianas, os quartis e a marca usam a folha declarada.
   O painel do Fundeb já estima a parte com os meses pela metade levados a
   um mês típico (#618). Com a mesma estimativa, o auditor refaz a conta
   fora da tela:
   - a mediana da UF sobe de R$ 8.298 para R$ 8.542;
   - 29 redes têm a folha mais de 5% abaixo da real, como Poconé (+18,2%) e
     Porto Alegre do Norte (+22,9%);
   - **a seleção muda**: entram Poconé (o menor IDEB entre elas, 4,1) e
     Porto Alegre do Norte, e sai São José do Xingu.
4. **A capital:** Cuiabá é a única rede acima de 500 mil habitantes em MT.
   Não tem semelhantes na UF e nunca entra no quadro (detalhe).

## O que funciona para ele

- A seleção, o critério dito, o link para o painel e o CSV. O caminho do
  quadro ao painel é curto.
- O painel do Fundeb já faz a estimativa certa para os meses pela metade
  (#618): o modelo de solução existe no produto.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-09 | bloqueia | **A seleção usa a folha declarada, abaixo da real nos meses pela metade.** 77 das 141 redes têm mês pela metade. A comparação avisa linha a linha, mas as medianas, os quartis e a marca "gasta mais e entrega menos" usam a folha declarada. A seleção perde redes que gastam mais e põe outras no lugar. Pedido: a folha por aluno **estimada**, com cada mês pela metade levado ao mês típico da rede (a mediana dos meses completos, sem dezembro, como a parte do Fundeb #618). A estimada é usada nas medianas, nos quartis, na marca e no gráfico; a declarada fica ao lado, e a tela diz qual é qual. | MT 2025, anos iniciais: com a estimada, Poconé (+18,2%, IDEB 4,1) e Porto Alegre do Norte (+22,9%) entram no quadro e São José do Xingu sai; a mediana vai de R$ 8.298 a R$ 8.542; 29 redes ficam mais de 5% abaixo da real. | P5, P2, P4, P6 |
| QG-10 | atrapalha | **Dois "folha por aluno" para a mesma rede, sem explicação.** O quadro da comparação diz R$ 10.890 para Santa Terezinha (folha inteira ÷ matrículas). O painel da rede, aberto pelo link, mostra R$ 15.613 de mediana entre as escolas (só meses completos, sem a Secretaria). Pedido: no painel da rede, a folha por aluno da rede inteira, na mesma conta da comparação (com a estimada do QG-09), e uma frase dizendo por que ela difere da conta entre as escolas. Na comparação, a nota diz que o painel tem a conta por escola. | Santa Terezinha 2025: R$ 10.890 na comparação, mediana de R$ 15.613 entre as escolas no painel. | P5, P2, P6 |

**Detalhes** (sem issue própria):
- A capital (Cuiabá, único porte acima de 500 mil em MT) não tem
  semelhantes na UF e nunca entra no quadro. A tela poderia dizer isso na
  linha dela ("porte sem outras redes na UF"). Comparar capitais exigiria
  outras UFs carregadas.

## Veredito

**Adotaria em piloto** (mantido, orientando produto), **com uma condição**:
o QG-09. Num tribunal, a seleção automática não pode depender de como o mês
foi declarado. O produto já sabe estimar o mês pela metade (o Fundeb, #618),
mas a comparação não usa essa estimativa. O QG-10 é a trilha de evidência:
o mesmo número no quadro e no painel, ou a diferença explicada.

## Encaminhamento

Duas issues, com a aprovação do developer: QG-09 → #658 (a folha por
aluno estimada nos meses pela metade, usada na seleção) e QG-10 → #659 (o
mesmo número no painel e na comparação). O detalhe da capital fica registrado aqui.

## Andamento

- QG-09 → #658, entregue (#660, 2026-11-29): a folha por aluno e a parte do Fundeb estimadas (meses pela metade ou que faltam no mês típico da rede), usadas na seleção, nas medianas e no gráfico, com a declarada embaixo. Com a estimada, Poconé e Porto Alegre do Norte entram no quadro e São José do Xingu sai.
- QG-10 → #659, entregue (#662, 2026-11-29): o cartão "Folha por aluno da rede" no painel, o mesmo número da comparação (estimada e declarada), com a diferença para a conta entre as escolas e o link à comparação com a rede destacada.
