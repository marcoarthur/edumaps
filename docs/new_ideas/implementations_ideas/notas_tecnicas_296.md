# Nota técnica 296: o mapa da cidade com a oferta da etapa (#641)

Um PR: #642. Achado QM-03 da sexta avaliação da P3
(`docs/personas/publicos/avaliacoes/2026-11-29-p3-vale-abrir-aqui.md`), a
rodada em que o veredito da P3 subiu para **adotaria**. No mesmo dia, o
épico #368 (planos de gestão) foi fechado: as sete issues estavam entregues.

## O problema

- O mapa guia do `/mercado` (#634) mostrava onde estão as crianças, mas as
  escolas só apareciam no raio do ponto clicado: achar "muitas crianças e
  pouca oferta" pedia clicar ponto a ponto e cruzar de memória.

## Decisões (as do pedido da issue)

- `GET /api/mercado/escolas?bbox=&camada=`: as escolas em funcionamento da
  caixa visível que oferecem a etapa da camada (0–4: creche + pré-escola;
  5–9: anos iniciais; 10–14: anos finais; 15–19: médio; na renda, as
  privadas), com as matrículas da etapa; mais de 2.000 → 400.
- No mapa: os pontos por rede, nas cores já validadas, com o raio pela raiz
  das matrículas (área proporcional, 3 a 10 px), o tooltip com o nome e as
  matrículas, carregados junto dos setores (mesma caixa, mesma ordem de
  pedidos); a legenda diz o que os pontos são.

## Resultado

- Pindamonhangaba (centro, 0–4 anos): 34 escolas com creche e pré-escola
  na tela, em 0,19 s; os setores escuros a leste (Vila São Paulo) só com
  escolas públicas.

## Testes

- `mercado.t` (a etapa, só quem oferece, a renda, a caixa grande);
  vitest da legenda dos pontos.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev` (com os itens da #429
  e da #634).
