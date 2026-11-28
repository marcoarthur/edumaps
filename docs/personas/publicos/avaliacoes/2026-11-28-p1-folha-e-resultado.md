# Reavaliação: P1 quer saber se a escola rende como as parecidas, com menos por aluno (2026-11-28)

Rodada da P1 (gestora escolar), em modo autônomo a pedido do developer. A
anterior (2026-11-28, a folha por aluno da escola contra a rede) teve o
veredito **adotaria**, com P1-FA-01 → #622 (#623) entregue. Desde então, o
painel da rede ganhou o custo do reforço (#628) e "A folha por aluno e o
IDEB" (#627).

- **Avaliou:** só a P1.
- **Material:** o painel financeiro da EMEB Orzina de Amorim Soares
  (51088541, Cuiabá, INSE nível IV) em 2025 e o painel da rede com o
  gráfico da folha por aluno e o IDEB. Telas no Chrome, com os dados de
  demonstração locais.
- **O trabalho que ela faria:** na reunião com a secretaria, mostrar que a
  escola recebe pouco por aluno e que, mesmo assim, o resultado é
  parecido com o das escolas do mesmo perfil (ou não), para pedir apoio
  com argumento.
- ⚠️ Simulação: não substitui uma diretora de verdade.

## O que ela fez

1. **O painel da escola:** "a folha desta escola foi de R$ 4.552 por aluno
   (836 matrículas): a 3ª menor das 81 escolas…", a mediana do INSE nível IV
   (R$ 6.523) e os profissionais por 100 alunos. Nada sobre o resultado.
2. **O IDEB da escola:** 5,0 nos anos iniciais (2023), no painel da escola
   (outra tela). Para comparar com as escolas do mesmo perfil, ela vai ao
   painel da rede: no gráfico "A folha por aluno e o IDEB", a escola é um
   ponto entre 72, achado passando o mouse ponto a ponto.
3. **A comparação que ela queria:** as 25 escolas de INSE nível IV têm IDEB
   mediano de 5,4 nos anos iniciais; a rede, 5,6. A escola dela, com uma das
   menores folhas por aluno, fica abaixo das duas. A conta sai da tabela dos
   pontos, não da tela da escola.

## O que funciona para ela

- A folha por aluno da escola contra a rede, com a posição e o porquê.
- O gráfico da rede com a tabela dos pontos.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| P1-FA-02 | atrapalha | **"Com menos por aluno, minha escola rende como as parecidas?" não tem resposta no painel da escola.** O painel da escola compara a folha por aluno com a rede, mas não o resultado; o ponto da escola no gráfico da rede não se destaca. Pedido: no bloco da folha por aluno do painel da escola, o IDEB da escola (último ano, por etapa) ao lado da mediana do IDEB das escolas do mesmo nível de INSE e da rede, e o gráfico da rede (folha por aluno × IDEB) com a escola destacada. Avisos: os do gráfico da rede (anos diferentes, associação não é causa); escola sem IDEB diz por quê. | EMEB Orzina (51088541): R$ 4.552 por aluno (3ª menor de 81); IDEB 5,0 (anos iniciais, 2023) contra 5,4 no INSE nível IV e 5,6 na rede | P1, P2 |

## Veredito

**Adotaria** (mantido). A conta do dinheiro está na tela da escola; a do
resultado, que dá o argumento, ainda pede a tela da rede e a tabela.

## Encaminhamento

Uma issue (modo autônomo): P1-FA-02 → #631.

## Andamento

- 2026-11-28: #631 (PR #632) mergeado: P1-FA-02 resolvido. O painel da
  escola diz o IDEB dela contra o das escolas do mesmo INSE e o da rede
  (EMEB Orzina: 5,0 contra 5,6 e 5,8, na edição de 2023) e mostra o gráfico
  da rede com a escola destacada. O mesmo PR corrigiu o gráfico da #627,
  que usava IDEB de 2005 de algumas escolas.
