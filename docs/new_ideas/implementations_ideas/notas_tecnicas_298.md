# Nota técnica 298: as crianças longe da oferta e o link da cidade (#645, #646)

Um PR: #647. Achados QV-03 e QV-04 da avaliação da P6 (onde faltam creches
em Pindamonhangaba). No mesmo dia, o developer decidiu o posicionamento da
P5: ambos, com separação de produto (registrado na persona P5).

## O problema

- "Quantas crianças pequenas moram longe de uma creche?" só saía cruzando os
  setores e as escolas numa ferramenta de mapas (QV-03).
- O link do `/mercado` sem ponto clicado abria o mapa do Brasil (QV-04).

## Decisões

- **A conta:** as crianças da faixa da camada nos setores cujo ponto
  representativo (`ST_PointOnSurface`) fica a mais de 1 km e de 2 km da
  escola mais próxima com a etapa (0–4: creche; 5–9: anos iniciais; 10–14:
  anos finais; 15–19: médio), em distância geográfica exata. Contam as
  escolas do entorno do município (a caixa da malha mais 0,05°): a criança
  atravessa a divisa; a tela diz quantas são do município e quantas dos
  vizinhos.
- **Desempenho:** o vizinho mais próximo por KNN numa CTE sem índice levou
  mais de 10 min em São Paulo e foi abandonado; `EXISTS` com `ST_DWithin`
  nas escolas do índice levou 10 s; com as escolas da etapa numa tabela
  temporária indexada (`ON COMMIT DROP`), 5 s. Variantes com a distância
  mínima ou a distância plana aproximada não ganharam. Ficou a tabela
  temporária com cache no processo por (município, camada, anos):
  Pindamonhangaba 0,16 s; São Paulo ~5 s na primeira vez.
- **O mapa:** os setores longe com contorno tracejado escuro, desligável.
- **O link:** `ibge`, `camada`, `c` (centro) e `z` (zoom) no endereço.
- Corrigido no caminho: o teste `conveniadas.t` (#643) punha escolas no
  mesmo ponto do `mercado.t` (corrida com `-j4`); foram para outro ponto.

## Resultado

- Pindamonhangaba: 3.239 das 10.207 crianças de 0 a 4 anos (31,7%) a mais
  de 1 km de uma escola com creche; 589 (5,8%) a mais de 2 km (a medição da
  avaliação, 674, só contava as creches do município).

## Testes

- `mercado.t` (os dois setores, 1 e 2 km, os anos iniciais, renda 400, 404)
  e o vitest do texto, do destaque e do link.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens do
  mercado (#429, #634, #641) e a carga dos setores.
