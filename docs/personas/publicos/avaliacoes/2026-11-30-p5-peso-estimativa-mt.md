# Reavaliação: P5 confere o peso da estimativa na seleção de MT (2026-11-30)

13ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). Os dois achados da anterior (12ª, o papel de
trabalho de Poconé) foram entregues:
- QG-11 → #663 (#666);
- QG-12 → #664 (#665).

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - `/municipio/comparar-redes?uf=MT&ano=2025`: o quadro "gastam mais e
    entregam menos", com a dependência ("também com a folha declarada" ou
    "só com a estimada"), a marca "estimativa frágil" e o CSV com o SHA-256
    da planilha (#663);
  - os painéis de Santa Cruz do Xingu e de São José do Xingu;
  - dados locais: 141 de 142 redes com folha, todas com o SHA-256.
- **O trabalho que ele faria:** antes de assinar a seleção, o auditor do
  TCE-MT confere duas coisas:
  - se a marca "estimativa frágil" separa as seleções em que a estimativa
    pesa;
  - se alguma rede ficou de fora por causa da estimativa.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **A dependência:** nos anos iniciais, o quadro diz que Poconé e Porto
   Alegre do Norte entram "só com a estimada". As outras quatro redes
   entram também com a declarada. O papel de trabalho cita a frase da tela
   e o SHA-256 do CSV.
2. **O peso da estimativa:** a marca "estimativa frágil" conta meses
   estimados (4 ou mais). O auditor compara a estimada com a declarada, e
   a contagem não acompanha o peso:

   | Rede | Meses estimados | Estimada sobre a declarada | Frágil? |
   |---|---|---|---|
   | Tabaporã | 6 | +0,0% | sim |
   | Salto do Céu | 4 | +0,2% | sim |
   | Poconé | 2 | +18,2% | não |
   | Porto Alegre do Norte | 3 | +22,9% | não |

   Em Tabaporã, os seis meses pela metade já estão no valor de um mês
   típico ou acima dele. A estimativa não acrescenta nada, e a rede leva a
   marca. Poconé e Porto Alegre do Norte, as duas que só entram pela
   estimada, não levam a marca. Quatro redes com menos de 4 meses estimados
   sobem mais de 10%. Quatro redes frágeis sobem menos de 2%.
3. **Quem ficou de fora:** pela folha declarada, São José do Xingu entraria
   nos anos iniciais, e Jaciara nos anos finais. Nenhuma das duas tem mês
   estimado. Elas saem porque a estimativa das outras redes do porte sobe o
   corte (o P75). No porte de 5 a 10 mil habitantes, o P75 vai de R$ 9.406
   (declarada) para R$ 9.714 (estimada). Porto dos Gaúchos, com 6 meses
   estimados (+24,9%), passa à frente de São José do Xingu (R$ 9.442,
   folha completa).

   O quadro lista só as redes marcadas pela estimada. As que a declarada
   marcaria e a estimada não marca não aparecem em lugar nenhum da tela.
   O auditor só as acha recalculando o quadro com a coluna da declarada do
   CSV.
4. **O painel da rede frágil:** o painel de Santa Cruz do Xingu diz "os 5
   meses pela metade ou que faltam no valor de um mês típico", mas não usa
   a palavra "frágil" da comparação.

## O que funciona para ele

- A frase da dependência e o SHA-256 da planilha entram no papel de
  trabalho como estão. As 141 redes têm o SHA-256.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-13 | atrapalha | **A marca "estimativa frágil" conta meses, não o peso da estimativa.** Pedido: <ul><li>o grau da estimativa como o quanto ela soma à folha declarada (em %), na tabela, no quadro e no CSV;</li><li>a marca "estimativa frágil" pelo peso (ex.: a estimada mais de 10% acima da declarada), com o corte dito na tela;</li><li>os meses estimados continuam como detalhe.</li></ul> | MT 2025: Tabaporã (6 meses, +0,0%) e Salto do Céu (4, +0,2%) são frágeis. Poconé (2, +18,2%) e Porto Alegre do Norte (3, +22,9%) não são, e são as duas que só entram pela estimada. | P5, P4, P2 |
| QG-14 | atrapalha | **As redes que a estimativa tira da seleção não aparecem.** Pedido: <ul><li>no quadro, as redes que a folha declarada marcaria e a estimada não marca, numa lista à parte, com o motivo: o corte do porte subiu com a estimativa das outras;</li><li>o corte (P75) do porte nas duas folhas, ao lado.</li></ul> | MT 2025: São José do Xingu nos anos iniciais e Jaciara nos anos finais, ambas sem mês estimado. No porte de 5 a 10 mil, o P75 sobe de R$ 9.406 para R$ 9.714. | P5, P2, P6 |

**Detalhes** (sem issue própria; podem entrar junto do QG-13):
- O painel da rede não diz "estimativa frágil" quando a comparação diz. O
  cartão da folha por aluno da rede deveria usar a mesma marca e o mesmo
  corte.

## Veredito

**Adotaria em piloto** (mantido, orientando produto). A dependência
entregue no #663 vale como está. O que falta é a medida:
- a marca de fragilidade aponta para redes em que a estimativa não pesa e
  deixa de fora as que ela decide (QG-13);
- quem a estimativa exclui some da tela (QG-14).

Para um tribunal, a exclusão pesa tanto quanto a inclusão. O município que
ficou de fora pode questionar o critério.

## Encaminhamento

Duas issues, com a aprovação do developer:
- QG-13 → #667 (o peso da estimativa, com o detalhe do painel);
- QG-14 → #668 (as redes que a estimativa tira da seleção).

## Andamento

- QG-13 → #667, entregue (#669, 2026-11-30): o peso da estimativa (o quanto a estimada soma à declarada) na tabela, no quadro, no CSV e no painel da rede; a marca "estimativa frágil" acima de 10%. Em MT, Poconé e Porto Alegre do Norte passam a frágeis; Tabaporã e Salto do Céu deixam de ser.
- QG-14 → #668, entregue (#670, 2026-11-30): no quadro, à parte, as redes que a declarada marcaria e a estimativa das outras tirou, com o corte do porte nas duas folhas; o aviso na tabela e a coluna no CSV. Em MT, São José do Xingu (anos iniciais) e Jaciara (anos finais).
