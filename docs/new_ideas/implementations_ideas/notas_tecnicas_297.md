# Nota técnica 297: a lista das creches conveniadas com a prefeitura (#643)

Um PR: #644. Achado QG-03 da sétima avaliação da P5
(`docs/personas/publicos/avaliacoes/2026-11-29-p5-conveniadas.md`).

## O problema

- A comparação de redes dizia quantas matrículas de creche e pré-escola
  havia nas privadas conveniadas com a prefeitura (#518), mas não quais
  escolas eram, onde ficavam nem quanto cada uma atendia; a lista só saía da
  base de análise numa planilha.
- A frase contava "21 escolas" (todas as conveniadas da `mv_rede_escolas`),
  mas só 17 tinham creche ou pré-escola, e 6 não tinham coordenada.

## Decisões (as do pedido da issue)

- `GET /api/network/:codigo_ibge/conveniadas`, por consulta (sem migração):
  as privadas em funcionamento com parceria com a prefeitura
  (`tp_poder_publico_parceria` 1 ou 3, o critério da matview), com creche ou
  pré-escola, uma a uma (bairro, esfera, categoria, matrículas, se tem
  coordenada), e quantas ficam sem educação infantil ou sem coordenada.
- A tela lista as conveniadas sob a nota, com o link para o mercado em volta
  de cada uma (sem coordenada, para o perfil); a frase da nota passa a
  contar as da lista. Sem a lista (erro), volta ao número da matview.

## Resultado

- Cuiabá: 17 conveniadas com creche ou pré-escola (1.284 e 533 matrículas,
  os mesmos totais), 4 sem educação infantil e 6 sem coordenada.

## Testes

- `t/04-api/network/conveniadas.t` (quem entra e quem fica de fora);
  vitest da lista e da contagem da frase.

## Pendente

- LXC: `deploy_backend_dev` e `deploy_frontend_dev`.
