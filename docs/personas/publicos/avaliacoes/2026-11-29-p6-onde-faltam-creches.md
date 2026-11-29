# Reavaliação: P6 apura onde faltam creches em Pindamonhangaba (2026-11-29)

Rodada da P6 (terceiro setor e jornalismo de dados), a pedido do developer.
A anterior (2026-11-28, a folha por aluno citável) teve o veredito
**adotaria**, com QV-01 → #624 e QV-02 → #625 (#626) entregues. Desde então:
o mercado em volta de uma escola e de um ponto, com o mapa da cidade pelas
crianças por setor e a oferta da etapa (#429, #634, #641), os concorrentes
comparáveis (#636, #637) e a lista das creches conveniadas (#643).

- **Avaliou:** só a P6.
- **Material:** a página `/mercado` em Pindamonhangaba (camada 0–4 anos com
  as escolas de creche e pré-escola), a comparação de redes do município
  (taxa de atendimento e conveniadas), a ajuda e `/fontes`. Telas no Chrome,
  com os dados de demonstração locais.
- **O trabalho que ele faria:** a pauta "onde faltam creches em
  Pindamonhangaba", com um número para o título, o mapa para a matéria e o
  link para o leitor conferir.
- ⚠️ Simulação: não substitui um jornalista de verdade.

## O que ele fez

1. **O contexto:** na comparação de redes, a taxa de atendimento da creche
   e as vagas que faltam pela meta do PNE (estimativa, com o aviso de que
   não é o indicador oficial). É o "quanto" do município.
2. **O mapa:** no `/mercado`, com a camada das crianças de 0 a 4 anos por
   km² e as escolas com creche e pré-escola por cima, ele vê as manchas
   escuras a leste e a sudoeste com poucas escolas. É a imagem da pauta.
3. **O número do título:** "quantas crianças pequenas moram longe de uma
   creche?" A tela não diz. Ele clica em pontos das manchas e soma de
   cabeça; para o título precisaria cruzar os setores com as escolas numa
   ferramenta de mapas. Feita fora da tela: **cerca de 3.239 das 10.207
   crianças de 0 a 4 anos (32%) moram em setores a mais de 1 km da creche
   mais próxima**, e 674 a mais de 2 km (36 escolas com creche no
   município).
4. **O link do mapa:** ele quer mandar ao editor o mapa da cidade como está
   na tela (o município, a camada e o enquadramento). O endereço só ganha o
   ponto depois de um clique; sem clique, o link abre o mapa do Brasil.
5. **As conveniadas:** a lista das conveniadas com a prefeitura sai da
   comparação de redes, com o bairro: ele vê quais creches a prefeitura paga
   e onde ficam.

## O que funciona para ele

- O mapa das crianças com a oferta por cima; a lista das conveniadas; a
  fonte e a data dos setores e do Censo no rodapé; o link de cada ponto.

## Achados novos

| Id | Gravidade | O quê | Evidência | Para quem |
|---|---|---|---|---|
| QV-03 | atrapalha | **"Quantas crianças pequenas moram longe de uma creche?" não tem resposta na tela.** O mapa mostra as manchas e as escolas, mas o número que resume a desigualdade da oferta só sai cruzando setores e escolas fora da plataforma. Pedido: para o município, a conta "crianças de 0 a 4 anos que moram a mais de 1 km (e de 2 km) da creche mais próxima", com o total e o percentual, os setores longe destacados no mapa guia (contorno) e a lista dos bairros com mais crianças longe; distância em linha reta do ponto representativo do setor, com o aviso de que a faixa de 0 a 4 inclui a idade da pré-escola e de que o raio ignora barreiras. Vale para as outras faixas e etapas (5–9 e anos iniciais…), pela camada escolhida. | Pindamonhangaba: ~3.239 das 10.207 crianças de 0 a 4 anos (32%) a mais de 1 km da creche mais próxima; 674 a mais de 2 km; 36 escolas com creche | P6, P2, P5 |
| QV-04 | incomoda | **O link do mapa da cidade não guarda o município nem o enquadramento.** Sem um ponto clicado, o endereço do `/mercado` não muda: o link enviado abre o mapa do Brasil, não a cidade e a camada da tela. Pedido: o município (e o enquadramento) no endereço desde a escolha, lido ao abrir. | Escolher Pindamonhangaba e a camada; o endereço segue `/mercado` | P6, P3 |

## Veredito

**Adotaria** (mantido). A imagem da pauta e a lista das conveniadas estão
prontas; o número do título (QV-03) ainda pede uma ferramenta de mapas, e o
link do mapa (QV-04) não abre a cidade.

## Encaminhamento

Duas issues: QV-03 → #645 (o número, na tela) e QV-04 → #646 (o link).

## Andamento

- 2026-11-29: #645 e #646 (PR #647) mergeados: QV-03 e QV-04 resolvidos. O
  `/mercado` diz quantas crianças da faixa moram a mais de 1 e 2 km de uma
  escola com a etapa (Pindamonhangaba: 3.239 das 10.207 de 0 a 4 anos,
  31,7%, a mais de 1 km de uma creche; 589 a mais de 2 km, contando as
  creches dos vizinhos), com os setores tracejados; o link guarda o
  município, a camada e a vista.
