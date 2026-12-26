# Nota técnica 388: a licença e os arquivos dos repasses em /fontes (#1068)

Ciclo de 2026-12-25/26, depois da nota 387. Achado TR-02 (P4,
"atrapalha") da rodada TR. PR #1070, mergeado com o OK do developer.
O LXC está fora desde 25/12 (~12 dias): o ciclo foi validado só no
Docker local.

## O que foi construído

- **O catálogo de `/fontes` aponta a tabela dos repasses** (`clean.transferencia_educ`); antes, `tabelas => []`, e só a data da carga aparecia. O cartão passa a mostrar a licença (CC-BY-4.0, CGU) e os arquivos baixados (url, sha256, bytes, data).
- **O manifesto acumula** no job que carrega aos pedaços: a opção `acumula_manifesto` do job (ligada na CGU) junta, no próprio `upsert` de `clean.import_metadata`, o manifesto desta carga ao gravado; a mesma URL é substituída.

## Decisões

- **Opção do job, não regra geral:** nos jobs que trocam a base inteira, o manifesto antigo descreveria arquivos que já não estão na tabela.
- **A junção no SQL** (jsonb, por URL), não lendo e regravando em Perl: uma ida ao banco, e os testes com banco simulado seguem valendo.
- **Nada reconstrói o passado:** no LXC, o manifesto atual só tem os arquivos de 2024 (a última carga apagou os outros); 2025 e 2026 voltam quando forem recarregados.

## Testes e validação

- `t/05-tasks/manifesto_acumulado.t` (contra o banco); `t/04-api/fontes.t` (falha sem a correção); `t/05-tasks/ingestao_p0.t` ajustado. CI verde.
- Docker local reconstruído; `/fontes` local com a licença e os 12 arquivos de 2025.
- 12 arquivos de `t/05-tasks` falham contra a base local também no `main` (serviço analítico, rede externa, envio de mensagens).

## O que deu errado

- Um crash do cliente no meio da suíte. O comando guardava o `Fontes.pm` num stash para provar que o teste falha sem a correção; o stash já tinha voltado, e nada se perdeu. Fica o cuidado: a prova "falha sem a correção" vai num worktree, não num stash do working tree.

## Pendências

- **Deploy no LXC na volta** (#1065 já está lá; #1069 e #1070 não): `rex prepare`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_frontend_dev`; sem `deploy_db_dev` (nada em `data_pipeline/`).
- `/municipio/dinheiro` sem o mês dos repasses (sem issue); FV-02 (decisão do developer).
