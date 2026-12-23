# Nota técnica 386: o vigia das cargas, os repasses de 2024 e 2026 e o mapa dos vídeos

Ciclo de 2026-12-23, depois da nota 385. Achados FV-01 e FV-03 da rodada FV.
PRs #1065 (#1063) e #1066 (#1064), mergeados com o OK do developer; a carga
dos repasses com o OK de download do developer (23/12).

## O que foi construído

- **O vigia de progresso das cargas olha o diretório do próprio job** (#1063). Ele listava só os ficheiros soltos de `data/ingestao`; a CGU baixa em `data/ingestao/cgu`, então o download ficava invisível, e os ficheiros parados de outras cargas faziam a assinatura não mudar. Em 14/10 a carga dos repasses caiu por `[STALL]` assim. Agora, durante um job que declara `dir_trabalho` (12 jobs), a assinatura usa a árvore desse diretório.
- **Os repasses federais de 2024 e de 2026 no LXC**: 24 ZIPs mensais da CGU (~90 MB). A base passa de só 2025 a 2024 (12 meses, 5.570 municípios, R$ 48,19 bi), 2025 e 2026 (12 meses, dezembro parcial; R$ 57,13 bi). O documento do conselho mostra os repasses do ano escolhido.
- **O mapa de fundo dos vídeos** (#1064): a fixture do demo responde a cada pedido de tile do OSM com um SVG desenhado na hora (um bairro fictício, contínuo entre tiles e zooms). Nenhum tile é baixado, nenhum lugar real aparece.

## Decisões

- **O diretório do job, não um vigia mais tolerante:** aumentar o prazo esconderia o defeito; olhar o que o job escreve é o progresso real.
- **Desenhar o fundo, não baixar tiles:** a política de uso dos tiles do OSM proíbe baixar em massa, e o ponto fictício do seed cai na Venezuela: tiles de verdade mostrariam um lugar real com outro nome. O vídeo diz que o fundo é ilustrativo.

## O que deu errado

- **O deploy derrubou a carga de 2024.** O script de deploy local rodava o `deploy_db_dev`, que reinicia o Postgres do LXC, numa mudança só de backend. A carga caiu às 16h15 UTC, depois de 2h30 resolvendo os CNPJ das UEx. Os CNPJ já resolvidos ficaram no cache (`clean.cnpj_municipio`), e a carga refeita levou 9 min. O script agora só roda o `deploy_db_dev` com `DEPLOY_DB=1`.
- **A resolução dos CNPJ é a parte lenta da carga da CGU** (1h40 para 2026, a BrasilAPI devolvendo 503 de vez em quando): carga nova da CGU no LXC é coisa de horas na primeira vez.

## Testes e validação

- `t/05-tasks/ingestion_runner.t`, subteste 7c (falha sem a correção); `node --test e2e/demo/lib/tiles.test.mjs` (4 testes). CI verde nos dois PRs.
- Deploy do #1065 local e no LXC (`Runner.pm` por md5); o #1066 não deploya (só `e2e/demo`).

## Pendências

- Com 2026 escolhido, o cabeçalho do documento diz "os repasses de 2026" sem avisar que dezembro é parcial (sem issue).
- FV-02: onde os vídeos ficam até o canal (decisão do developer).
- `t/02-models/sinasc_nascidos.t` e `t/04-api/rede/assessor.t` falham contra a base local também no `main`.
