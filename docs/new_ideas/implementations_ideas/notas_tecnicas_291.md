# Nota técnica 291: o custo do reforço e a folha por aluno contra o IDEB (#627, #628)

Dois PRs: #629 (#628) e #630 (#627, empilhado sobre o #629 e retargetado
para o `main` antes do merge do pai). Achados QN-01 da décima avaliação da
P2 e QR-01 da quadragésima avaliação da P4, em modo autônomo.

## O problema

- "Quanto custa levar as escolas mais vulneráveis à folha por aluno típica
  da rede?" só saía de uma planilha: (mediana − folha por aluno) ×
  matrículas, escola a escola (QN-01).
- "As escolas que recebem mais por aluno têm IDEB maior?": a folha por aluno
  e o IDEB estavam em telas separadas (QR-01).

## Decisões (as recomendadas, em modo autônomo)

- **#628, só no frontend:** a lista da #625 já traz a folha por aluno e as
  matrículas. A simulação escolhe a etapa e os níveis de INSE (padrão: o
  mais baixo com 3 escolas ou mais), soma (mediana − folha por aluno) ×
  matrículas das escolas abaixo da mediana, dá o equivalente em
  profissionais pelo salário total típico do magistério da rede × 13 e
  marca as escolas na lista.
- **#627:** por etapa do IDEB, as escolas da conta (sem as só de educação
  infantil) com o IDEB do último ano; correlação de Pearson calculada no
  backend; o IDEB médio nas metades pela mediana da folha por aluno; menos
  de 30 escolas leva o aviso "não dá para concluir". A força segue a
  convenção usual de |r| (< 0,2 quase nula; < 0,4 fraca; < 0,6 moderada).
- **O gráfico:** dispersão em SVG próprio (sem biblioteca nova), um painel
  por etapa (sem eixo duplo), marcadores de 9 px com anel de 2 px do fundo,
  área de hover maior que o ponto, tooltip no mouse e no foco do teclado,
  tabela dos pontos. A cor do INSE é uma rampa ordinal azul de 4 passos
  (`#86b6ef`, `#3987e5`, `#1c5cab`, `#0d366b`), validada com o
  `validate_palette.js --ordinal` no fundo claro; os níveis presentes ocupam
  os passos em ordem; sem INSE em cinza `#898781`. O app não tem modo
  escuro.

## Resultado (Cuiabá 2025)

- Reforço: 14 das 25 escolas de INSE nível IV abaixo da mediana
  (R$ 6.922); cerca de R$ 9 milhões por ano, ~124 profissionais.
- IDEB: anos iniciais, r = 0,14 (72 escolas; 5,34 × 5,61 nas metades);
  anos finais, r = 0,45 (28 escolas; 3,99 × 4,58), com o aviso de poucas
  escolas.

## Testes

- `finance_por_aluno.t` com o IDEB; vitest da simulação e do painel.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev` (roteiro).

## Errata (2026-11-28)

Os números do IDEB desta nota usavam o **último IDEB de cada escola**, que
pode ser de 2005 (Cuiabá, anos finais), ao lado dos de 2023. A conferência
visual da #631 achou o erro; o PR #632 passa a usar só a edição mais
recente de cada etapa. Em Cuiabá 2025: anos iniciais 50 escolas, r = −0,11
(quase nula), IDEB 5,82 × 5,71 nas metades; anos finais 7 escolas,
r = 0,19, com o aviso de poucas escolas. Os 0,14 (72 escolas) e 0,45 (28)
acima não valem.
