# Reavaliação: P4 pergunta se a folha por aluno se associa ao IDEB (2026-11-28)

Quadragésima rodada da P4 (academia), em modo autônomo a pedido do
developer. A anterior (2026-11-24, trigésima nona) teve o veredito
**adotaria**, com QF-01 → #583 (#584) entregue. Desde então, a folha da rede
inteira (#610), a folha e o Fundeb (#611, #618) e a folha por aluno na rede
e na escola, com a lista e as fontes (#619, #622, #624, #625).

- **Avaliou:** só a P4.
- **Material:** o painel da rede de Cuiabá pelo município (2025), com o
  bloco da folha por aluno e a lista das escolas; o painel de uma escola com
  o IDEB; `/fontes`; a ajuda de financeiro e folha. Telas no Chrome, com os
  dados de demonstração locais.
- **O trabalho que ela faria:** para um artigo sobre gasto e resultado nas
  redes municipais, saber se as escolas que recebem mais por aluno têm IDEB
  maior em Cuiabá, controlando pelo nível socioeconômico, e com a conta
  refeita a partir da tela.
- ⚠️ Simulação: não substitui uma pesquisadora de verdade.

## O que ela fez

1. **A folha por aluno:** o bloco da rede dá a regra (meses por escola e
   completos, levados a 12, pelas matrículas do Censo), a fonte (SIOPE,
   SICONFI, Censo, INSE) e a lista das 167 escolas. Ela aprova o método: é
   explícito e se refaz.
2. **O IDEB:** está no painel de cada escola, uma a uma. Nenhuma tela põe
   a folha por aluno e o IDEB lado a lado. Para responder, ela teria de
   abrir 101 painéis de escola, ou baixar o CSV da base e cruzar numa
   planilha (o CSV da base não traz a folha por aluno da conta da tela).
3. **A conta que ela faria (fora da tela):** com a folha por aluno de 2025 e
   o IDEB de 2023 das escolas de Cuiabá, a correlação é **0,11 nos anos
   iniciais** (73 escolas) e **0,45 nos anos finais** (28 escolas); nos anos
   finais, o IDEB médio é 3,99 na metade com menos folha por aluno e 4,58 na
   metade com mais. Ela lembra o que a tela precisaria dizer: anos
   diferentes (folha de 2025, IDEB de 2023), associação não é causa, o nível
   socioeconômico confunde, e 28 escolas é pouco.

## O que funciona para ela

- A folha por aluno com método, fonte e lista na tela, refazível.
- O IDEB por escola, com o ano, no painel da escola.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QR-01 | atrapalha | **"A folha por aluno se associa ao IDEB?" não tem resposta na tela.** A plataforma tem as duas medidas por escola, mas em telas separadas; a associação só sai de uma planilha. Pedido: no painel da rede, um painel "a folha por aluno e o IDEB": as escolas num gráfico de dispersão (folha por aluno × IDEB do último ano, por etapa do IDEB), com a cor do nível de INSE; a correlação com o número de escolas; a comparação do IDEB médio entre a metade com menos e a com mais folha por aluno; quantas escolas ficaram de fora (sem IDEB, sem matrícula); e os avisos: anos diferentes, associação não é causa, o INSE confunde, poucas escolas. Cada ponto leva ao painel da escola. | Cuiabá: r = 0,11 nos anos iniciais (73 escolas) e 0,45 nos anos finais (28); IDEB 3,99 × 4,58 nas metades dos anos finais | P4, P2, P5, P6 |

Não é achado (exportação): o CSV da base não traz a folha por aluno da
conta da tela. Com o painel pedido, a resposta fica na tela; a exportação
acompanha depois, se for o caso.

## Veredito

**Adotaria** (mantido). O método da folha por aluno é o que ela pediria;
falta a tela que cruza o gasto com o resultado, a pergunta central do
artigo.

## Encaminhamento

Uma issue (modo autônomo): QR-01 → #627.

## Andamento

- 2026-11-28: #627 (PR #630) mergeado: QR-01 resolvido. O painel da rede
  tem "A folha por aluno e o IDEB": anos iniciais r = 0,14 (72 escolas),
  anos finais r = 0,45 (28 escolas, com o aviso de poucas escolas), na cor
  do nível socioeconômico, com a tabela dos pontos.

- 2026-11-28 (errata): a conta da avaliação e a do PR #630 usavam o último
  IDEB de cada escola (há escolas com o último IDEB em 2005). Com só a
  edição de 2023 (PR #632): anos iniciais r = −0,11 (50 escolas), anos
  finais r = 0,19 (7 escolas). A associação que a pesquisadora via (0,45
  nos anos finais) vinha de notas antigas; o achado QR-01 continua
  resolvido, com a conta certa.
