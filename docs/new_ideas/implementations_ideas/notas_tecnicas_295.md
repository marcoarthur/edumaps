# Nota técnica 295: vale abrir aqui? O mercado em volta de um ponto (#634)

Um PR: #640. Fase 2 do mercado em volta da escola (#429), com as decisões do
developer de 2026-11-29: município + clique no mapa (sem geocodificação
externa); camada guia pela faixa de idade escolhível e pela renda; um ponto
por vez, com o link.

## O que foi construído

- **A leitura a partir de um ponto:** o `em_volta` da escola passou a chamar
  `_leitura(lat, lon, raio, ano, %o)`, a mesma conta para a escola e para o
  ponto livre (`em_volta_ponto`). O ponto precisa cair num município
  (`ST_Contains` na malha); sem escola de referência, sem a linha dos
  índices nem as unidades da mesma mantenedora.
- **Rotas:** `GET /api/mercado?lat=&lon=&raio=` (404 fora do Brasil, 400
  com coordenadas inválidas); `GET /api/mercado/municipio/:ibge` (a caixa,
  para enquadrar o mapa); `GET /api/mercado/setores?bbox=&camada=` (os
  setores na caixa, com a geometria simplificada a 0,0001° e o valor:
  crianças da faixa por km² ou a renda média do responsável; mais de 3.000
  setores → 400, "aproxime o mapa"; cache de 1 h).
- **Página `/mercado`:** o autocomplete do município, o seletor da camada,
  o raio, o mapa guia e a leitura (os blocos saíram para
  `MercadoLeitura.svelte`, usado também pelo mercado da escola).
  "Explorar outro ponto →" no mercado da escola.
- **O mapa guia:** 5 classes pelos quantis dos setores visíveis, numa rampa
  ordinal azul validada com o `validate_palette.js --ordinal` (a primeira
  tentativa, a partir do passo 100, falhou no contraste do passo claro e foi
  trocada pela que começa no passo 250); setor sem dado em cinza.

## O que a conferência no navegador mudou

- A roda do mouse rolava a página por cima do mapa e afastava o zoom: agora
  só dá zoom depois do primeiro clique no mapa.
- Ao escolher o município, o mapa enquadrava o território inteiro, abaixo do
  zoom mínimo da camada (13), e os setores não apareciam: o mínimo baixou
  para 9, e o limite de 3.000 setores do servidor cuida das cidades grandes.

## Resultado

- Pindamonhangaba: um ponto no centro, 1 km, em 0,43 s; a camada da cidade
  (227 setores na tela) em 0,05 s.

## Testes

- `mercado.t` (o ponto, o município, a camada, a caixa grande, a caixa do
  município, 400/404); `MercadoPontoPage.test.js` com um stub do mapa.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev`, depois da carga dos
  setores (item da #429 no roteiro).
- Reavaliar a P3 com a fase 2.
