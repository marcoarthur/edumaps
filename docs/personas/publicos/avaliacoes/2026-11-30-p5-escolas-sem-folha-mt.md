# Reavaliação: P5 leva a fiscalização à escola, em Poconé (2026-11-30)

15ª rodada da P5 (órgãos de controle e conselhos), orientando produto
(linha institucional). Os dois achados da anterior (14ª, o alcance e os
cortes da seleção) foram entregues:
- QG-15 → #671 (#673);
- QG-16 → #672 (#674).

A rodada foi feita no modo autônomo autorizado pelo developer em
2026-11-30.

- **Avaliou:** só a P5, na pergunta da linha institucional.
- **Material:**
  - o quadro da comparação de MT, com o alcance e os cortes (#671, #672);
  - o painel de folha e Fundeb de Poconé, com a folha por aluno entre as
    escolas;
  - dados locais: Censo 2025 e a folha do SIOPE de 2025.
- **O trabalho que ele faria:** com a seleção fechada, o auditor do
  TCE-MT passa à execução em Poconé, uma das redes do quadro. A pergunta
  típica da P5 é: "o recurso do Fundeb chegou às escolas que mais
  precisam?". Ele usa a parte do painel que compara a folha por aluno
  entre as escolas, por nível socioeconômico (INSE) e IDEB.
- ⚠️ Simulação: não substitui um auditor de verdade.

## O que ele fez

1. **As escolas do painel:** o painel diz "o município declarou a folha por
   escola em todos os meses (6 escolas)". A folha por aluno vai de R$ 7.097
   a R$ 53.976 entre essas escolas. Uma delas tem 103 profissionais por 100
   alunos.
2. **As escolas da rede:** pelo Censo 2025, Poconé tem **15** escolas
   municipais em funcionamento, com 3.666 matrículas. Só 6 aparecem na
   folha do SIOPE, com 1.744 matrículas (48%). As outras 9 escolas, com
   1.922 alunos, não têm nenhuma linha de folha. Os profissionais delas
   devem estar lançados nas 6 escolas que aparecem: a folha toda da rede
   (R$ 26,6 milhões) está nas 6.
3. **O que isso faz com a pergunta:** a folha por aluno das 6 escolas
   inclui quem trabalha nas outras 9. Os R$ 53.976 por aluno e os 103
   profissionais por 100 alunos não descrevem a escola, e sim a forma como
   o município declara. Comparar as escolas por INSE ou IDEB com esses
   números leva a conclusões erradas. O painel não diz que faltam 9
   escolas.
4. **Na UF:** em MT, 43 das 141 redes com folha têm escola municipal sem
   nenhuma linha de folha. São 88 escolas e 19.015 matrículas. Em 14 redes,
   mais de 20% das matrículas estão nessas escolas. Na média, a folha por
   escola cobre 96% das matrículas do estado, mas o problema se concentra
   em algumas redes, e Poconé está entre elas.

## O que funciona para ele

- A folha por aluno da rede inteira (#659) não depende disso: ela soma a
  folha toda e divide por todas as matrículas. A seleção do quadro não é
  afetada.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QG-17 | atrapalha | **O painel da rede não diz quais escolas municipais ficaram sem folha, e a comparação entre escolas fica distorcida.** Pedido: <ul><li>no painel da rede, "X de Y escolas municipais com folha declarada (Z% das matrículas)", com a lista das escolas sem folha e as matrículas delas;</li><li>quando parte relevante das matrículas está em escolas sem folha, um aviso junto da folha por aluno entre as escolas: a folha dessas escolas deve estar lançada nas que aparecem, e a folha por aluno delas fica acima da real;</li><li>no quadro da comparação, a parte das matrículas em escolas sem folha de cada rede, como aviso.</li></ul> | Poconé: 6 de 15 escolas com folha (48% das matrículas); folha por aluno de até R$ 53.976 e 103 profissionais por 100 alunos. Em MT: 43 redes, 88 escolas e 19.015 matrículas sem folha por escola; 14 redes com mais de 20%. | P5, P2, P1 |

## Veredito

**Adotaria em piloto** (mantido, orientando produto). A seleção entre
redes está pronta para o papel de trabalho. Na execução, a pergunta "o
recurso chegou às escolas que mais precisam?" ainda não tem resposta em
redes como Poconé. Não é porque o dado falta, e sim porque a tela não diz
que metade das escolas ficou fora da folha por escola (QG-17).

## Encaminhamento

Uma issue, aberta no modo autônomo autorizado pelo developer: QG-17 → #675.

## Andamento

- QG-17 → #675, entregue (#676, 2026-11-30): no painel da rede, "6 de 15 escolas municipais do Censo com folha declarada no ano (48% das matrículas)" em Poconé, a lista das escolas sem folha e o aviso a partir de 20% das matrículas; o aviso na comparação (14 redes em MT) e no CSV.
