# Reavaliação: P5 lê o quadro de MT nos anos finais (2026-12-01)

21ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). O achado da anterior (20ª) foi entregue: QG-23 →
#687 (#688).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - o quadro "gastam mais e entregam menos" de MT nos **anos finais**,
    depois do #687, com a tabela das leituras;
  - para conferir, as notas do SAEB e a aprovação das escolas, tiradas da
    base, não da tela.
- **O que ele faria:** as últimas rodadas olharam os anos iniciais. O plano
  anual do TCE-MT também cobre os anos finais, e o auditor repete ali o
  roteiro: o resumo, a tabela das leituras e as frases de cada rede.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **O resumo e a tabela.** "3 redes marcadas entre as 45 avaliadas nos
   anos finais; resiste a mais leituras: Santa Terezinha (3 de 3)". Na
   tabela:
   - Santa Terezinha: 3 de 3;
   - Canarana: 2 de 3;
   - Poconé: 1 de 4.

   As edições anteriores ficam "sem leitura" em Santa Terezinha e Canarana:
   nos anos finais, poucas redes municipais têm nota em mais de uma edição.
2. **Canarana, IDEB 2,2.** É o menor IDEB da tabela, 2,5 abaixo da mediana
   do porte. O auditor pergunta o que puxa esse número para baixo: a
   aprovação (reprovação e abandono) ou o aprendizado (a nota do SAEB)? As
   duas respostas levam a fiscalizações diferentes. Reprovação alta leva a
   olhar o fluxo e a correção de idade-série. Nota baixa com aprovação alta
   leva a olhar o ensino. A tela mostra só o IDEB.

   Na base, as duas escolas de Canarana com nota em 2023 têm aprovação de
   92% e 98% e notas do SAEB de 165 a 185, muito abaixo das redes do porte.
   A entrega menor é de aprendizado, não de fluxo. O auditor só soube disso
   consultando a base.
3. **As edições anteriores de Canarana.** A linha diz "abaixo do 1º quartil
   do porte em 2019". Na base, o IDEB de 2019 vem de outra escola (EMEB
   Coronel Vanick), que não tem nota em 2023. A comparação entre edições
   mistura escolas diferentes, e a linha não diz isso.
4. **A ordem da tabela.** Santa Terezinha (3 de 3) fica à frente das redes
   com 3 de 4, porque a ordem é pela parte. Nos anos finais, onde as
   edições anteriores quase sempre faltam, quem tem menos dados pode subir.
   O auditor anota, mas não pede mudança: a regra está escrita no método.

## O que funciona para ele

- A tabela das leituras funciona nos anos finais sem adaptação, e o "sem
  leitura" é honesto.
- O "IDEB de 2 escolas" e as edições anteriores ajudam a ver quanto dado há
  por trás de cada rede.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-24 | atrapalha | **O IDEB da rede não separa o aprendizado da aprovação.** Pedido: <ul><li>em cada rede do quadro, as duas partes do IDEB: a nota padronizada do SAEB (aprendizado) e a aprovação (fluxo), com a mediana do porte de cada uma;</li><li>uma frase que diga qual das duas puxa o IDEB para baixo;</li><li>no CSV, as duas colunas.</li></ul> | MT 2025, anos finais: Canarana tem IDEB 2,2, com aprovação de 92% e 98% nas duas escolas e notas do SAEB de 165 a 185 (o aprendizado, não o fluxo). | P5, P2, P6 |
| QG-25 | detalhe | **As edições anteriores comparam escolas diferentes sem dizer.** Pedido: na linha das edições anteriores, quantas escolas entram em cada edição e o aviso quando não são as mesmas da edição atual. | Canarana, anos finais: o IDEB de 2019 vem da EMEB Coronel Vanick, sem nota em 2023; o de 2023 vem de outras duas escolas. | P5 |

**Observação, sem pedido:** a ordem pela parte N/M põe "3 de 3" à frente de
"3 de 4" (nota técnica 318). Fica para a decisão de método do developer.

## Veredito

**Adotaria em piloto** (mantido, orientando produto). O quadro dos anos
finais se lê como o dos anos iniciais, com menos dado por trás de cada
rede. Para propor uma fiscalização, o auditor precisa saber se a entrega
menor é de aprendizado ou de fluxo (QG-24).

## Encaminhamento

As issues dependem da aprovação do developer: QG-24 e QG-25.
