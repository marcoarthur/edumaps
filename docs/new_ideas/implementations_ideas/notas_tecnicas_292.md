# Nota técnica 292: o IDEB da escola contra o das parecidas, e só a edição mais recente (#631)

Um PR: #632. Achado P1-FA-02 da avaliação da P1 (a folha e o resultado da
escola), em modo autônomo; corrige também a #627 (PR #630).

## O problema

- O painel da escola comparava a folha por aluno com a rede, mas não o
  resultado: "com menos por aluno, minha escola rende como as parecidas?"
  pedia o gráfico da rede e a tabela (P1-FA-02).
- Na conferência visual, o bloco mostrou "IDEB dos anos finais (2005):
  2,8": o gráfico da #627 usava o **último IDEB de cada escola**, e algumas
  escolas só têm nota de 2005 numa etapa.

## Decisões

- **Só a edição mais recente de cada etapa** entra no gráfico da rede e nas
  comparações; quem não tem nota nela conta como sem IDEB. Os textos dizem
  "edição mais recente".
- **No painel da escola**, por etapa: o IDEB dela, a mediana do mesmo nível
  de INSE (com 3 ou mais) e a da rede, e o gráfico da rede com a escola
  destacada (anel escuro, rótulo "esta escola", legenda). A creche não tem
  IDEB; escola sem nota na edição diz por quê.

## Resultado (Cuiabá 2025)

- Gráfico da rede: anos iniciais 50 escolas, r = −0,11 (era 72, 0,14); anos
  finais 7 escolas, r = 0,19, com o aviso de poucas escolas (era 28, 0,45).
- EMEB Orzina (51088541): IDEB 5,0 nos anos iniciais contra 5,6 no INSE
  nível IV e 5,8 na rede.

## O que aprendemos

- A conferência visual de um número com cara de normal (2,8 de IDEB) achou
  o erro que os testes não pegavam: os testes só tinham notas de um ano.
  O teste novo põe uma nota de 2005 ao lado das de 2023.
- A errata ficou na nota 291, no ciclo e na avaliação da P4.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev` (roteiro).
