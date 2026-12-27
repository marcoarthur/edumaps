# Nota técnica 394: a escola paralisada ou extinta no perfil e na sugestão (#1081)

Ciclo de 2026-12-27, depois da nota 393. Achado BU-01 (atrapalha; P4, P5,
P6) da rodada BU. PR #1084, mergeado com o OK do developer, depois da
validação visual. O LXC está fora desde 25/12: validado só no Docker local.

## O que foi construído

- **O perfil confere a situação antes do serviço R.** `EduMaps::Model::EscolaSituacao->da_escola` lê o Censo mais recente da escola. Fora do Censo: 404 ("Escola não encontrada no Censo Escolar"). Paralisada ou extinta: a resposta `fora_de_funcionamento` (a situação, o último Censo em atividade, o último IDEB e a frase), sem chamar o R; a tela mostra a situação, sem as comparações, com o atalho para o painel.
- **A sugestão do nome traz a situação e é uma por escola** (`DISTINCT ON (co_entidade)`, o Censo mais recente), com o `%`/`_` do texto escapados.
- **Demo** `escola-fora-de-funcionamento` (51 s), com a escola fictícia paralisada no seed.

## Decisões de design

- **A checagem no backend, não no R.** O R só sabe comparar as em funcionamento (`include_inactive`); a pergunta "esta escola funciona?" é de cadastro, e o backend responde com duas consultas, sem o custo da chamada ao serviço.
- **200 com `fora_de_funcionamento`, não um erro.** A escola existe; o que falta são as comparações. O 404 fica para o INEP fora do Censo.
- **O painel segue aberto para a paralisada:** ele já respondia 200 com o histórico; o perfil aponta para ele.

## O que deu errado

- **A rodada BU mediu a busca errada.** `/api/school/search` (o catálogo `clean.escolas`) não tem tela; a busca pública é a paginada, que já filtrava as em funcionamento. O achado continuou valendo pelos outros caminhos (a sugestão, os links, o INEP digitado), e o PR registra a correção. Lição: antes de medir uma rota numa rodada, conferir qual tela a usa.
- **A sugestão repetia a escola por ano do Censo.** Com o mesmo id, o autocompletar (que usa o id como chave da lista) quebrava. A base local tem só o Censo de 2025 e não mostrava; o demo, com a escola em 2023 e 2025, achou. Provavelmente atingia o LXC, que tem mais anos.
- O `profile.t` usava uma escola real, ausente no banco de fixtures do CI; com a checagem nova, daria 404. Passou a criar a sua.

## Pendências

- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083 e #1084; sem `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`. Conferir lá a sugestão com vários anos do Censo.
- FV-02 (decisão do developer).
