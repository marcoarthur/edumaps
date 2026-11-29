# Reavaliação: P3 escolhe o bairro de uma unidade nova no mapa (2026-11-29)

Sexta rodada da P3 (rede privada), a pedido do developer, com as duas fases
do mercado em volta entregues: a leitura em volta de uma escola (#429, PR
#635), os concorrentes certos e comparáveis (#636 e #637, PRs #638 e #639)
e o ponto livre no mapa (#634, PR #640). A anterior (2026-11-29, quinta) teve
o veredito **adotaria, em piloto, para escolher a cidade e ler o entorno da
unidade**.

- **Avaliou:** só a P3.
- **Material:** a página `/mercado` em Pindamonhangaba, com a camada das
  crianças de 0 a 4 anos por km² e a da renda, e a leitura em dois pontos.
  Telas no Chrome, com os dados de demonstração locais.
- **O trabalho que ele faria:** o grupo vai abrir uma unidade de educação
  infantil em Pindamonhangaba e precisa escolher o bairro: muitas crianças
  pequenas, famílias que podem pagar e pouca oferta por perto.
- ⚠️ Simulação: não substitui um mantenedor de verdade.

## O que ele fez

1. **O mapa da cidade:** escolhe o município e a camada "Crianças de 0 a 4
   anos por km²". Os setores mais escuros (mais de 466 crianças por km²)
   estão a leste (Vila São Paulo, Jardim Yassuda) e a sudoeste (Chácara da
   Galega), longe do centro. Troca para a renda e vê onde as famílias ganham
   mais.
2. **A oferta no mapa:** as escolas só aparecem depois do clique, e só as do
   raio de 1 km do ponto. Para saber se a mancha escura de Vila São Paulo já
   tem creches, ele clica nela; para comparar com a Chácara da Galega, clica
   lá; e volta ao centro. Cada clique troca a leitura inteira. O mapa da
   cidade, que mostra onde estão as crianças, não mostra onde está a
   oferta de creche e pré-escola: o cruzamento entre as duas, que é a
   decisão, ele faz de memória, clique a clique.
3. **A leitura de cada ponto:** responde bem (crianças por faixa, renda,
   matrículas por etapa no raio, os concorrentes com os índices). Com o
   link de cada ponto, ele guarda os candidatos.

## O que funciona para ele

- A densidade de crianças e a renda por setor na cidade inteira, sem
  planilha; a leitura completa em qualquer ponto; o link de cada candidato.
- Os concorrentes certos (sem as próprias unidades) e comparáveis pelos
  índices.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QM-03 | atrapalha | **O mapa da cidade mostra onde estão as crianças, mas não onde está a oferta.** As escolas só aparecem dentro do raio do ponto clicado; para achar o bairro com muitas crianças e pouca oferta, o mantenedor clica ponto a ponto e cruza de memória. Pedido: no mapa guia, as escolas da área visível que oferecem a etapa da camada escolhida (0–4 anos: creche e pré-escola; 5–9: anos iniciais; 10–14: anos finais; 15–19: ensino médio), por rede (pública, privada, conveniada), com o tamanho do ponto pelas matrículas da etapa; a legenda diz o que os pontos são. Na camada da renda, as privadas. | Pindamonhangaba: setores com mais de 466 crianças de 0 a 4 anos por km² a leste e a sudoeste; para saber a oferta de cada mancha, um clique e uma leitura por vez | P3, P2 |

## Veredito

**Adotaria** (sobe: de "em piloto, para escolher a cidade e ler o entorno"
para adotaria). As três perguntas do perfil têm resposta na tela: quantas
crianças há em volta e quem as atende, como os concorrentes se comparam e,
agora, se vale abrir num bairro sem escola. O que falta (QM-03) acelera a
escolha do bairro, mas não a impede: o mantenedor chega à resposta pelos
cliques. O posicionamento da P3 no plano de negócios segue com o developer.

## Encaminhamento

Uma issue: QM-03 → #641.

## Andamento

- 2026-11-29: #641 (PR #642) mergeado: QM-03 resolvido. O mapa guia mostra
  as escolas da área que oferecem a etapa da camada, por rede e pelo
  tamanho (Pindamonhangaba: 34 com creche e pré-escola; a leste, só
  públicas).
