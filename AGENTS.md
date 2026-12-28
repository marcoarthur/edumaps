# AGENTS.md

## Project: EduMaps

Plataforma educacional de mapeamento de escolas públicas brasileiras.
Stack: **Perl (Mojolicious) / R / PostgreSQL (PostGIS) / Sqitch / Leaflet.js**.

## Repo layout

```
backend/       Perl (Mojolicious) — API, models, controllers, roles
data_pipeline/ Sqitch migrations, database config
analysis/      R package (edumapsr) — analytics: ranking, similarity, indicators
frontend/      Svelte + Leaflet.js — mapas interativos
db/            Scripts auxiliares de banco
```

## Commit conventions (git-message)

```
<type>(<scope>): <subject>
```

Types: `feat`, `fix`, `test`, `refactor`, `docs`, `chore`, `perf`, `ci`
Scopes: `backend`, `frontend`, `data_pipeline`, `data`, `analytics`, `analysis`,
`db`, `infra`, `docker`, `deploy`, `docs`, `memory`, `diagramas`, `e2e`,
`tools`, `workflow`, `ci`
(o scope é **opcional**; um scope fora desta lista só gera **aviso**)

Máx. 50 chars no subject. Mensagem de commit em **PT-BR**.

Verificado automaticamente pelo hook `commit-msg` (ver **Git hooks**): formato e
`type` **bloqueiam**; `scope` desconhecido e subject > 50 **avisam** — só ~36%
do histórico cumpre os 50 caracteres, e bloquear seria pior que não ter hook
(risco apontado na #136).

## Git hooks (`tools/git-hooks/`)

Hooks versionados em `.githooks/` que aplicam as convenções acima. Instalar uma
vez por clone:

```bash
tools/git-hooks/install.sh   # git config core.hooksPath .githooks
```

- **`commit-msg`** (`tools/git-hooks/validate-commit-msg.pl`): valida a
  convenção. Bloqueia formato e `type`; avisa `scope` desconhecido, subject > 50
  e ponto final. Mensagens do git (`Merge`, `Revert`, `fixup!`, `squash!`) são
  isentas. Lógica em `lib/GitHooks/CommitMsg.pm`; testes com
  `prove tools/git-hooks/t`.
- **`pre-commit`** (`tools/git-hooks/pre-commit.pl`): **só avisa, nunca
  bloqueia**. (1) lembra o passo 3 do Workflow quando o commit toca
  `backend/`/`frontend/`/`analysis/`/`data_pipeline/` sem tocar
  `docs/funcionalidades/`; (2) corre `perlcritic` (Perl) e `lintr` (R) **apenas
  se estiverem instalados** e houver ficheiros staged da área. Não roda a suíte
  de testes (pré-falha por serviço externo).

Vivem em `tools/` (local, **não** vai ao deploy). Bypass pontual:
`git commit --no-verify` — escape, não caminho normal. Setup completo em
`tools/git-hooks/README.md`.

## Running tests (backend)

**Onde rodar depende da máquina** (mesma regra do frontend):

- **No host `ubaxala`** o backend roda no **perlbrew do host** e aponta para o
  **Postgres do Docker**. O default do `edu_maps.conf` é `ubatexu.lan:5432`, que
  é **outro banco** — sem `pgvector` e sem as migrations mais recentes (por isso
  `t/02-models/censo_dictionary.t` lá dá `skip_all`). É preciso forçar o alvo,
  senão a suíte roda contra a base errada e falhas legítimas aparecem:

  ```bash
  docker compose up -d db            # sobe o Postgres do Docker
  export EDUMAPS_DB_HOST=127.0.0.1   # sem isto, a suíte vai ao ubatexu.lan
  export ANALYTICS_URL=http://127.0.0.1:8000   # serviço analítico (R) do Docker
  ```

  O `ANALYTICS_URL` vale para os testes que chamam o serviço analítico (ex.:
  `t/05-tasks/city_analyticis.t`): o padrão do `edu_maps.conf` é a porta 8787,
  mas o contêiner `analytic` do Docker local publica a 8000.

  O `env -u PERL5LIB` é **obrigatório**: o `PERL5LIB` do shell tem caminhos de
  uma máquina antiga e faz o `prove` abortar antes de rodar qualquer teste.

- **Nos demais hosts** (`backend.edumaps`, `database.edumaps`,
  `analytic.edumaps`) é **exclusivamente o deploy em `ubatexu.lan`**: subir a
  mudança com `rex prepare` + `rex -H backend.edumaps deploy_backend_dev` e só
  então rodar.

```bash
cd backend
EDUMAPS_DB_HOST=127.0.0.1 env -u PERL5LIB prove -vl t/02-models/SchoolNetwork.t  # modelo isolado
EDUMAPS_DB_HOST=127.0.0.1 env -u PERL5LIB prove -vl t/04-api/network/            # API
prove -rl t/05-tasks                     # jobs R/Siope (depende de serviços externos)
yath -l t/02-models/SchoolNetwork.t     # runner moderno (preferido)
```

**IMPORTANTE**: sempre incluir `-l` (ou `-Ilib`) e rodar de `backend/`.
Sem `-l`, o módulo `EduMaps` não é encontrado e os testes falham com
"Can't find application class EduMaps in @INC".

**Suíte inteira em paralelo**: `prove -r -l -j4 t/` (~1 min, contra ~3 min em
série; o CI também roda com `-j4`). A config (`app_config.items`) é uma só
para todos os processos, então **todo teste que grava config chama
`ConfigSnapshot::guardar($dbh, ...)` antes da primeira escrita** (logo depois
do `Test::Mojo`). Além de devolver a config no fim, o `guardar` pega uma trava
do Postgres que faz esses testes rodarem um de cada vez; o resto segue em
paralelo. Teste que grava config sem o `guardar` volta a falhar com `-j4`
(429/409 e SMTP trocados) e pode deixar config gravada no banco.

**Escola de teste com INEP só do arquivo.** Teste que cria escola
(`clean.escolas`/`clean.censo_escolas`) declara o INEP como
`my $INEP = 'NNNNNNNN';` com um número que nenhum outro arquivo usa — prefixo
`60` (não há UF 60). Dois arquivos com o mesmo INEP apagam a escola e os dados
um do outro com `-j4`. A `99999999` não é criada por teste nenhum: é a "escola
que não existe" dos testes de 404 e o agregado da secretaria no SIOPE.
`t/06-tools/inep_teste_unico.t` acusa as duas coisas.

**Censo de teste no passado.** O Censo de uma escola de teste (e a matrícula
do mesmo ano) vai num ano **passado** (ex.: 2003 a 2007), nunca futuro: o ano
mais recente do Censo é global (`max(nu_ano_censo)`, no ranking e no
cluster), e uma escola em 2094 vira "o Censo atual" para os outros arquivos
que rodam ao mesmo tempo (#943). O mesmo `inep_teste_unico.t` acusa. Os anos
do PDDE e do `hoje` podem seguir no futuro: não são globais.

Alguns testes dependem de serviços externos e podem falhar por eles, não por
regressão: `t/05-tasks/osm.t` (API Overpass do OpenStreetMap, às vezes lenta ou
fora do ar) e `t/05-tasks/siope.t` (download do SIOPE). No CI eles são pulados
(`CI->skip_network`). Os jobs desses testes vão para uma fila própria
(`minion_filas`), para o minion local não os disputar. Antes de atribuir uma
falha a si mesmo, rodar o arquivo sem a mudança, em `git stash`.

**A base local não representa o produto em volume** (rodada LX, 2026-12-17).
No LXC, a `clean.remuneracao_municipal` tem 32,5 milhões de linhas; no Docker
local, 857 mil. Tela ou rota que agrega a folha (ou outra tabela com essa
diferença de volume) é **medida no LXC antes do merge**: no local ela abre em
3 s e no produto passa de 3 minutos (`/fontes`, comparar redes da UF, base de
análise). Agregar a folha a cada pedido não serve: ler de uma MV agregada.
O banco do LXC tem **8 GB livres**: um `REFRESH` que ordena a folha inteira de
uma vez enche o disco (`No space left on device`, #963). Agregado por pessoa
ou por escola sobre a folha vai **aos pedaços** (ano e prefixo do INEP), como
a `analytics.refresh_folha_escola_ano()`.

**A folha nacional de 2025 no LXC chegou com os rótulos quebrados** (#1026):
30,9 mi de linhas com `tipo = 'Profissionais do magistï¿½rio'` e
`mes = 'Marï¿½o'`, por fora do job do SIOPE (sem registro em
`import_metadata`). Consultas que filtram o magistério achavam 13
municípios. Consertado por `db/corrige_rotulos_folha.sh` (por UF, com
VACUUM) e a change `remuneracao_rotulos`, cujo verify falha se sobrar rótulo
quebrado. Carga nova da folha por fora do job: rodar o script antes do
deploy da change e conferir as MVs da folha (`analytics.mv_salario_rede*`)
depois, porque elas só se atualizam com `analytics.refresh_salario_rede()`.

Testes de SSE (`/api/task/progress`) precisam mandar
`Accept: text/event-stream`, como o EventSource do navegador; sem o cabeçalho a
rota devolve o estado do job em JSON.

**Testes do serviço analítico** (clustering, similaridade e injeção das
relações vindas desses jobs: `t/05-tasks/clustering*.t`,
`t/05-tasks/similarity.t`, `t/dbic/inject*.t`) chamam o serviço R pelo motor
`http`, o de todos os ambientes, e seguem o contrato dele. Usam
`CI->skip_analytics($t->app, ...)`: são **pulados** com
`analytics_engine` diferente de `http` ou com o serviço fora do ar (a mensagem
diz qual). No host, o `edu_maps.conf` já usa `http`; basta o contêiner
`analytic` de pé e o `ANALYTICS_URL` acima. O motor legado `pipe` (Rscript
local) não é testado: exigiria os pacotes dos scripts de `templates/rscripts`
no R do host e um serviço `edumaps_local` no `~/.pg_service.conf`.

**O provedor de LLM do serviço analítico** (#815) fica no R
(`analysis/edumapsr/R/llm-provider.R`). O padrão é `EDUMAPS_LLM_PROVIDER=auto`:
o Ollama local (`OLLAMA_HOST`, `OLLAMA_MODEL`) se ele responde e tem o modelo;
senão, o remoto (`EDUMAPS_LLM_REMOTE_*`). A ordem é o Painel de Configuração,
depois o ambiente, depois a detecção. No Docker local, o `analytic` alcança o
Ollama do host por `host.docker.internal`. O log do serviço diz o provedor e o
motivo (`[edumapsAnalytics] LLM: provedor=… motivo=…`). Detalhes e diagnóstico em
`docs/admin/llm-provedor.md`.

Os jobs desses testes vão para uma fila própria e sem o cache do cliente
(helpers de `t/lib/Utils.pm`): sem a fila, o minion do Docker local pega o job
antes do `perform_jobs`; com o cache, o R não regrava a tabela que o teste
confere.

## Running tests (frontend)

**Onde rodar depende da máquina:**

- **No host `ubaxala`** (a máquina local) o ambiente de teste é
  **preferencialmente Docker**. Não há `node` no host, então build e `vitest`
  vão no container, com o repositório montado:

  ```bash
  sg docker -c 'docker run --rm -v "$PWD/frontend/edumaps:/src" -w /src node:22-slim \
    sh -c "npm ci --no-audit --no-fund && npx vitest run"'
  # feature isolada: troque por `npx vitest run src/features/<feature>`
  ```

  O `sg docker` é necessário porque o `sudo` pediria senha.

- **Nos demais hosts** (`backend.edumaps`, `database.edumaps`,
  `analytic.edumaps`) é **exclusivamente o deploy em `ubatexu.lan`**:

  ```bash
  ssh root@backend.edumaps 'cd /opt/edumaps/frontend/edumaps && npm run test:run'
  # feature isolada:
  ssh root@backend.edumaps 'cd /opt/edumaps/frontend/edumaps && npx vitest run src/features/<feature>'
  ```

O build do frontend segue pelo container (`rex -H backend.edumaps deploy_frontend_dev`).

## Running tests (analytics / R)

Testes do pacote `analysis/edumapsr` (testthat). No CI rodam no workflow
`analytics-tests`, contra o **mesmo banco de fixtures** do backend
(`db/fixtures/ci_db.sh up`), então os testes de dicionário exercitam o schema
real em vez de se auto-pularem.

Localmente, com o Postgres do compose de pé:

```bash
cd analysis/edumapsr
Rscript -e 'testthat::test_local(reporter = "summary")'          # host
# ou, na mesma imagem/versão do CI (R 4.4.1):
db/fixtures/ci_db.sh up
PGHOST=127.0.0.1 PGPORT=55432 PGDATABASE=edumaps_ci \
  PGUSER=ci PGPASSWORD=ci \
  Rscript -e 'testthat::test_local(reporter = "summary")'
```

Sem banco, só `test-censo-dictionary.R` se auto-pula (`skip_if_no_db`); o resto
é puro (fontes em memória) e roda sempre.

**Toda dependência do `DESCRIPTION` fica instalada em todo ambiente** (#363):
Depends, Imports **e Suggests** (testthat, pkgload, plumber, devtools, eduBR),
no host, na imagem `analytic`, no LXC (`deploy_analytics_dev`) e no CI. A lista
sai do próprio `DESCRIPTION` pelo `inst/scripts/dependencias.R`, nunca de uma
lista à mão (as três que existiam divergiram). Dependência nova entra no
`DESCRIPTION` e pronto: o build da imagem, o deploy e o CI **falham** se ela
faltar.

```bash
cd analysis/edumapsr
Rscript inst/scripts/dependencias.R verificar DESCRIPTION    # rc=1 e a lista do que falta
Rscript inst/scripts/dependencias.R instalar DESCRIPTION https://cloud.r-project.org
```

No host, o `plumber` exige a biblioteca de sistema `libsodium-dev`
(`sudo apt-get install libsodium-dev`).

**O eduBR fica fixado num pino só** (#1091): `analysis/edumapsr/inst/edubr.lock`,
com a tag (`vX.Y.Z`) e o commit do eduBR. A imagem `analytic` (Dockerfile), o
CI (`analytics-tests.yml`) e o deploy no LXC (`Rexfile`) leem o commit desse
arquivo; o `Remotes` do `DESCRIPTION` repete o commit por extenso (o R não lê
outro arquivo), e `backend/t/06-tools/edubr_lock.t` falha se divergirem. Em
tempo de execução, o `/health` do serviço analítico, o rodapé de cada
relatório e a página de fontes (`/api/fontes/motor`) dizem a versão e o
commit do eduBR em uso.

Para atualizar o eduBR: no repositório dele, a mudança com a versão nova no
`DESCRIPTION` e no `NEWS.md`, o merge e a tag anotada `vX.Y.Z` no commit do
merge; aqui, o `Commit` e a `Tag` do `edubr.lock` e o `Remotes` do
`DESCRIPTION`, no mesmo PR, e a linha no `memory.md`. A edição mais recente do
IDEB vem do eduBR (`eduBR_ultima_edicao_ideb()`): a edição nova chega com a
versão nova dele, não com uma constante no `edumapsr`.

## Vídeo de demonstração por funcionalidade (decisão de 2026-12-23)

**Toda funcionalidade nova com tela ganha o seu demo no mesmo ciclo**: um
teste e2e que grava e narra o fluxo (`frontend/edumaps/e2e/demo/`, como
descreve o README da pasta), com os dados fictícios no
`backend/script/e2e_demo.pl`. O demo entra **no PR da funcionalidade** e é
gravado **antes de pedir a validação visual**:

```bash
EDUMAPS_PERL=$HOME/perl5/perlbrew/perls/perl-5.44.0/bin/perl \
  sg docker -c 'frontend/edumaps/e2e/demo/run.sh <funcionalidade>-<fluxo>'
```

Mudança sem fluxo de usuário (só backend, configuração da administração)
não precisa de demo; o PR diz isso. A regra nasceu quando se viu que, de 18
a 23/12, nenhuma funcionalidade nova tinha ganho vídeo. O canal no YouTube
espera 95% das funcionalidades com demo.

## Auditoria de telas (#1015)

A verificação que segura a **página-depósito** (a página que cresce uma
seção por funcionalidade nova): `frontend/edumaps/e2e/auditoria/`. Mede cada
página principal em desktop e celular (altura em telas, títulos, campos,
transbordo) e **falha** quando ela passa do **teto** de telas dela,
transborda ou abre com erro da API. Rodar antes de PR que acrescente uma
seção a uma página principal:

```bash
sg docker -c 'frontend/edumaps/e2e/auditoria/run.sh'            # públicas, dados do LXC
sg docker -c 'EDUMAPS_PERL=… frontend/edumaps/e2e/auditoria/run.sh --conta'   # gestor e rede, fixtures
```

Passou do teto: a resposta é a frase-resposta no alto, a seção recolhida, a
edição em página própria ou a lista com "mostrar todas", não subir o teto
(ver o README da pasta). Subir um teto é decisão explícita no PR.

## Running tests (frontend e2e — browser real via CDP)

Testes de integração/e2e da SPA rodam num **Chrome visível** (sem headless)
via plugin `opencode-chrome-devtools` (CDP), alvo `http://ubatexu.lan:8080`.

- **Cobertura**: todas as features da SPA, **exceto páginas unicamente de
  documentação ou solo-backend** (ver `docs/e2e/cobertura.md`).
- **Runbook**: setup do Chrome, fluxo padrão e nuances — `docs/e2e/README.md`.
- **Registro**: a cada rodada, atualizar `docs/e2e/cobertura.md` (PASS/FAIL +
  data).
- O plugin usa Chrome com `--remote-debugging-port=9222` e `--user-data-dir`
  dedicado (Chrome >=136 ignora a porta no profile padrão).

## Database

- Alvo dev: `edumaps_dev` (user: `devel`, pass: `senhaboa123`)
- Migrations em `data_pipeline/` (deploy/revert/verify)
- MVs em `analytics.*`, views limpas em `clean.*`
- Papel `edumaps_leitor` (Assistente do Censo e relatórios do motor R): **sem
  SELECT automático em `clean`** (change `leitor_grants_explicitos`). Tabela
  nova **pública** em `clean` → `GRANT SELECT ... TO edumaps_leitor` na própria
  migração; com **dado pessoal** ou interna → sem GRANT e o nome na lista de
  sensíveis de `backend/t/02-models/leitor_grants.t` (gate no CI). `analytics`
  mantém o SELECT automático.

### ⚠️ `docker compose up` NÃO reconstrói as imagens — o serviço `sqitch` mente sobre a base de dados

`docker compose up` reutiliza a imagem já construída. O serviço `sqitch` faz
`COPY . /repo` no build (`data_pipeline/Dockerfile`), portanto o `sqitch.plan`
que ele lê é **uma fotografia de quando a imagem foi construída**, não o
working tree.

Depois de mexer em `data_pipeline/` (qualquer change nova, ou uma correcção ao
`sqitch.plan`), é **obrigatório**:

```bash
docker compose build sqitch   # antes de `up`, ou `up` com `--build`
```

Sem isto, o contentor corre com um plano antigo e falha com:

```
Nothing to deploy (up-to-date)
Cannot find change <id> (<change>) in sqitch.plan
```

A mensagem **aponta para a base de dados e está errada**: é o build que está
obsoleto. Antes de investigar o registry, confirmar o plano dentro da imagem:

```bash
docker run --rm --entrypoint sh leaflet-sqitch:latest -c 'wc -l < /repo/sqitch.plan'
git grep -cE '^[a-z0-9_]+ ' -- data_pipeline/sqitch.plan
```

O mesmo se aplica a `backend`/`minion` (imagens de 4 dias correm código de 4
dias, sem o dizer): `docker compose build backend minion minion-analytics`.

### ⚠️ Existem DOIS contentores de base de dados em `ubatexu.lan`

Existem **dois** contentores de base de dados em `ubatexu.lan`, e ambos se
identificam como `Database` (`hostname` e prompt do psql são iguais). Só um
deles é o que o backend usa, e é o inverso do que o nome do target Sqitch
sugere.

| Contentor | SSH (porta) | IP | Acedido por | `pgvector` |
|---|---|---|---|---|
| `database.edumaps` | 2032 | `172.19.198.3` | **O backend real.** Alvo do `deploy_db_dev` do Rexfile. | disponível |
| `database.dev` | 2026 | `172.31.51.4` | O target Sqitch `dev_super`, isto é `ubatexu.lan:5432`. | **ausente** |

Nada resolve `database.edumaps` por DNS — os dois nomes vivem no `~/.ssh/config`
com portas diferentes. É por isso que a confusão passa despercebida.

Confirmação rápida de qual base se está a usar (não usar `getent`, que não
resolve os nomes):

```bash
# do backend: mostra a quem está ligado de facto
ssh root@backend.edumaps 'ss -tnp | grep :5432'      # deve apontar para 172.19.198.3
```

Regra: **antes de medir o estado dos dados, confirmar qual base se está a
medir.** O relatório de fontes foi escrito contra `database.dev` e mediu um
estado que não é o do produto.

### 🔴 `sqitch revert` SEM limite reverte o banco INTEIRO — usar sempre `--to`

`sqitch revert <target>` **sem nenhum limite reverte TODAS as changes** do
banco, deixando o registry vazio e o schema desfeito. Não há `--yes` que torne
isso seguro e **não há caminho trivial de volta**: o `deploy` seguinte falha
com `Missing required changes`, porque o plano depende de changes que já não
existem no registry. Bancos com bind mount (`./pgdata`) preservam o registry
corrompido entre `down`/`up`, pelo que o dano sobrevive ao restart.

**Regra obrigatória — limitar sempre o revert com `--to`:**

```bash
sqitch revert <target> --to <change>      # reverte só o que vem DEPOIS de <change>
```

`--to` (alias `--change`/`--to-change`) aceita os mesmos selectores de
`sqitchchanges`, incluindo símbolos de revisão — como no git:

```bash
sqitch revert dev_docker --to censo_labels_consumers   # nome da change
sqitch revert dev_docker --to @HEAD^-1                 # só a última
```

Ou seja: `--to <change>` reverte o que foi aplicado **depois** de `<change>`;
`<change>` e tudo antes dela permanecem deployadas. Sem `--to`, o revert é
total. `sqitch revert --help` e `sqitch help changes` documentam os selectores.

🔴 **Em produção, nunca usar `revert`.** O caminho correcto para corrigir uma
change deployada é uma **change nova** (ver secção seguinte). O que já
aconteceu: um `sqitch revert dev_docker` sem `--to` reverteu as 117 changes do
banco local e obrigou a reconstruir o ambiente inteiro (2026-10-14).

### ⚠️ `sqitch change_id` é irreversível: nunca editar `requires` nem reordenar changes já deployadas

O `change_id` de uma change é o SHA-1 dos seus metadados, que incluem a lista
`requires` **e o `change_id` do pai** (a change anterior no plano). Logo:

- adicionar/remover uma dependência numa change já deployada **muda o seu id**
  e, em cascata, o de todas as changes seguintes do plano;
- mover uma change já deployada para outra posição no plano **também** quebra
  a cadeia.

`sqitch` deixa de encontrar as changes deployadas e aborta com
`Cannot find change <id> (<nome>) in sqitch.plan`. O registry não se
repara sozinho, e o `sqitch rewrite` **não existe** em Sqitch 1.6.1.

Isto já aconteceu: os commits `a13718c` (editou `requires` de 10 changes já
deployadas) e `83a77c5` (moveu `import_metadata_fase0` no plano) partiram o
`sqitch deploy` em todas as bases. Foram reparados a 2026-10-01 — ver
`memory.md`.

**Antes de tocar no `sqitch.plan`:**

1. `sqitch status --target <t>` está limpo?
2. Alguma das changes a editar já está deployada em algum alvo?
3. Se sim: **não editar.** Criar uma change nova.

Dependência nova entre changes já deployadas resolve-se com `requires`
apenas se **nenhuma** delas foi deployada; caso contrário, a resposta certa é
uma change nova.

### `sqitch verify` é um gate (issue #160)

O CI roda `db/fixtures/ci_db.sh verify` (step do workflow `backend-tests`)
depois do `up`. No banco recém-deployado as changes estão em ordem de plano,
portanto o gate **não** esbarra no erro histórico abaixo.

- **Os `verify/*.sql` têm de falhar mesmo.** O Sqitch 1.6.1 só considera a
  verificação falhada quando o script produz **erro**; um `SELECT 1 FROM …` que
  devolve `f` (ou 0 linhas) conta como sucesso. Por isso os verifies escrevem
  `DO $$ … RAISE EXCEPTION '…' $$;` — ver `verify/analytics_ausencia_visivel.sql`.
  Até a issue #160 os verifies eram `SELECT` e nunca falhavam.
- **`information_schema.columns` não lista colunas de materialized views.**
  Verificar matviews por `pg_attribute`/`pg_matviews`, nunca por
  `information_schema` (era a causa do verify `rede_escolas_etapas` rebentar
  sempre com `division by zero`).
- **`sqitch verify` global no registry de produção falha com ~45 "Out of
  order"**, porque `import_metadata_fase0` foi movida no plano depois de já
  estar deployada. É um facto histórico do registry, não do código; o gate de
  CI não o reproduz (banco fresco, ordem de plano) e não é corrigível sem
  mentir ao registry.

### Versão citável dos índices (`indices-vN`, #462)

Os seis índices de `clean.mv_escolas_scores` têm versão citável, publicada em
`/fontes`, na resposta do ranking de escolas (`indicador.versao`) e no CSV
(`versao_indice`). **Change que mude a fórmula da MV sobe a versão**, nos
dois lugares, no mesmo PR:

1. `$INDICES_VERSAO` e uma linha nova no topo de `@INDICES_HISTORICO`
   (`EduMaps::Model::Rank::School`), com a data e o que mudou;
2. o `COMMENT ON MATERIALIZED VIEW clean.mv_escolas_scores` da própria change
   (`VERSÃO indices-vN (…)`);
3. os textos que dizem qual é a versão atual (#501): em
   `docs/ajuda/comunidade/rankings.md`, a frase "A atual é a **`indices-vN`**"
   (com o que mudou) e o exemplo do nome do arquivo; o cabeçalho da §2.2 de
   `docs/analises/ivet.md` ("Versão citável dos seis scores", com o
   histórico); e os exemplos "ex.: `indices-vN`" de
   `fontes-e-metodologia.md` e `base-de-analise.md`.

`t/02-models/indices_versao.t` falha se algum deles divergir. Correção só de
texto do método (`%METODO`) não sobe a versão.

A versão do IVET (`ivet-vX.Y`, #489) é outra e também é publicada em
`/fontes` (cartão "IVET do EduMaps") e no painel da escola. Mudou a versão do
IVET → no mesmo PR, os **quatro** lugares: `ivet_versao()`
(`analysis/edumapsr/R/ivet.R`), `formula` do `inst/ivet-card.yml`, o cabeçalho
de `docs/analises/ivet.md` e uma linha nova no topo de `@HISTORICO`
(`EduMaps::Model::Ivet::Versao`). `t/02-models/ivet_versao.t` falha se
divergirem.

## Key conventions (Perl/Mojolicious)

- ResultSets herdam de `EduMaps::Schema::ResultSet::Base` (compõe SearchHelpers, Geo, Aggregates, etc.)
- `ResultSet->as_hash->get_all` retorna `Mojo::Collection` de hashrefs
- `geojson_features()` (role `Geo`) retorna coluna `feature` (JSON string)
- Controller: `render(json => $hashref)` para objetos, `render(text => $str, format => 'json')` para GeoJSON strings
- Credenciais de teste/db NUNCA commitadas; manter em `edu_maps.conf` (não versionado)
- Validação de `codigo_ibge` na rota retorna **404** (não 400) para formato inválido

## Skills

Arquivos de skill em `.opencode/skills/`:

| Skill | Arquivo | Quando usar |
|-------|---------|-------------|
| agent-persona | `agent-persona.md` | Sempre (persona e anti-padrões) |
| browser-automation | `browser-automation.md` | Testes e2e da SPA em Chrome real via CDP (runbook em `docs/e2e/`) |
| perl-mojolicious | `perl-mojolicious.md` | Código backend Perl/DBIC/Mojolicious |
| postgres-postgis | `postgres-postgis.md` | Queries SQL, MVs, PostGIS, schema |
| sqitch-migrations | `sqitch-migrations.md` | Criar/revisar migrations Sqitch |
| r-analytics | `r-analytics.md` | Scripts R, edumapsr, clustering, SIOPE |
| frontend-svelte | `frontend-svelte.md` | UI Svelte 5/Leaflet: mapas, legendas, padrões reutilizáveis |
| edumaps-requirements | `edumaps-requirements.md` | Engenharia de requisitos: entrevista, formalização (RF) e issue no GitHub — apenas no **modo planning** (não no modo build) |
| plano-de-negocios | `plano-de-negocios.md` | Manter o plano de negócios (`~/Documents/EduMaps/Business-Plan`, git local) em dia: fim de ciclo, rodada de personas e decisão de negócio. Também em `.claude/skills/` (symlink) |

## Personas de curadoria

Arquivos de perfil **e memória** em `docs/personas/`. Diferente das skills
(instruções estáticas), as personas usam um **modelo com memória**: registram
inputs e mantêm um loop de perguntas → respostas → follow-ups.

⚠️ **A curadoria está dividida entre dois repositórios.** O `eduBR` tem o
acervo e o loop dele; aqui só fica o Tech Lead. Ver os dois blocos abaixo.

### Personas do `eduBR` — curadoria mudou de repo

O loop de curadoria do pacote `eduBR` **mudou para o próprio repositório dele**
(`~/Projects/eduBR`, AGENTS.md lá tem o protocolo). Este repositório **não
mantém mais o loop**: aqui o `eduBR` é só **fonte de dados** (via
`service = "edumaps"`), não um objeto de curadoria.

🔴 **O repositório `eduBR` é somente-leitura para este projeto.** NUNCA escrever
nele — nem arquivo de persona, nem `AGENTS.md`, nem `memory.md`, nem backlog;
NUNCA rodar rodada de curadoria lá; NUNCA abrir PR, issue ou commit naquele
repositório. Qualquer achado sobre o `eduBR` é registrado **aqui**, neste
repositório.

| Persona | Foco | Onde está (leitura) |
|---------|------|---------------------|
| Pesquisadora educacional | ML p/ questões nacionais/regionais/municipais | `eduBR/docs/personas/pesquisadora-educacional.md` |
| Especialista em ML | ML clássico + modelagem avançada | `eduBR/docs/personas/especialista-ml.md` |
| Gestora escolar | Acompanhamento da escola vs painel municipal/estadual | `eduBR/docs/personas/gestora-escolar.md` |

⚠️ As cópias em `docs/personas/` deste repositório são **histórico congelado**:
ficaram para trás quando o acervo foi movido, e já divergiram das do repo
`eduBR`. Permanecem aqui **de propósito**, como registro do que já foi curado —
não editar, não apagar, não usar como fonte da verdade. Para o perfil ou a
memória correntes, ler no repo `eduBR`.

### Persona ativa neste repositório

Uma persona atua sobre **todo o projeto** (não sobre o `eduBR`):

| Persona | Arquivo | Foco |
|---------|---------|------|
| Tech Lead | `docs/personas/tech-lead.md` | Organiza o acervo (`docs/` + Zotero) e propõe direções/oportunidades técnicas |
| Estrategista de negócios | `docs/personas/estrategista-de-negocios.md` | Dona do plano de negócios: leva ciclos, rodadas e decisões ao plano, pela skill `plano-de-negocios` |
| Especialista em análise geoespacial | `docs/personas/especialista-geoespacial.md` | Avaliadora (não é público do plano): a relevância e o método das análises geoespaciais para estados e grandes municípios (escala, unidade, classificação, agregação regional, rede estadual). Achados viram issue só com o OK do developer |

### Personas de público (plano de negócios)

As seis personas dos públicos do plano de negócios
(`~/Documents/EduMaps/Business-Plan/publicos-alvo.md`) ficam em
`docs/personas/publicos/` e **avaliam funcionalidades** do ponto de vista de
quem usa ou paga: P1 gestor escolar, P2 secretaria municipal, P3 rede privada,
P4 academia, P5 órgãos de controle, P6 terceiro setor.

- **Quando:** ao fechar uma funcionalidade (ou um épico) que muda o que um
  público vê. Só avaliam as personas a que a funcionalidade se aplica; as
  outras registram "não se aplica" com o motivo, na matriz do `README.md`.
- **Como:** protocolo no `docs/personas/publicos/README.md` (material: ficha,
  ajuda, spec e as telas com os dados de demonstração). Cada persona guarda a
  avaliação em "Entradas"; a consolidação vai para `avaliacoes/`.
- **Achados viram issue só com a aprovação do developer.**
- **Fechamento do ciclo (obrigatório):** ao fim de cada ciclo, junto da nota
  técnica (passo 8 do Workflow), registrar em
  `docs/personas/publicos/ciclos/AAAA-MM-DD-<tema>.md` o progresso e o
  impacto para **cada** público (P1 a P6), inclusive "sem impacto" com o
  motivo, e a linha do ciclo em "Progresso por ciclo" de cada persona.
- São **simulações**: não substituem a conversa com usuários reais.

### Loop do Tech Lead (acervo do projeto)

1. **Ativar**: ler `docs/personas/tech-lead.md` + o mapa `docs/indice.md`.
2. **Inventariar**: varrer `docs/` e a coleção Zotero `EduMaps`
   (`~/Code/perl/DBIX/zotero.sqlite`, **read-only**).
3. **Diferenciar**: apontar duplicatas, órfãos, lacunas e artefatos desatualizados.
4. **Priorizar**: direções `[alta]`/`[média]`/`[baixa]` **com rastro** à fonte
   (`Z:<itemID>` ou caminho em `docs/`).
5. **Atualizar** `docs/indice.md` e registrar a passada (entrada datada) em
   `tech-lead.md`.
6. **Veredito** por passada.

## Documentação funcional (`docs/funcionalidades/`)

Catálogo central das **funcionalidades** do EduMaps, em markdown, de **alto
nível** (capacidades de negócio — não rotas, arquivos ou funções). Serve para
sintetizar o produto (PDF, wiki, apresentações) e entender rapidamente o que a
plataforma faz.

- **Estrutura**: um arquivo por **capacidade**, agrupado por módulo —
  `busca/`, `analise/`, `gestor/`, `comunidade/`, `plataforma/`.
- **Índice/síntese**: `docs/funcionalidades/README.md` (tabela Módulo ·
  Capacidade · resumo · status).
- **Template**: `docs/funcionalidades/_template.md` (copie para criar uma nova
  capacidade).
- **Front-matter YAML**: `titulo`, `modulo`, `status`, `audiencia`,
  `relacionadas` — facilita gerar outros formatos.
- **Status**: 🟢 ativo · 🟡 parcial · ⚪ planejado · 🔴 descontinuado.
- **Regra de manutenção**: mudou uma funcionalidade ou nasceu uma nova →
  atualize o arquivo da capacidade e o `README.md` (passo 3 do Workflow).
- **Anti-padrão**: não documentar implementação (rotas, classes, funções). Escreva
  a capacidade, ex.: "Sistema pode gerir o processo de compra via cadastro de
  fornecedores e iterações com o parceiro fornecedor."

## Code style

- `use utf8;` em todos os módulos
- `Mojo::Base -role, -signatures` para roles; `Mojo::Base 'DBIx::Class::Core'` para Results
- PT-BR em comentários e docs; identifiers em inglês

## Workflow

```
plano → execução → aprovação
```

1. **Plano**: propor o plano e alinhar decisões antes de tocar em código.
2. **Execução**: implementar e validar (testes/lint/build) conforme as
   convenções acima. Commits em PT-BR seguindo `<type>(<scope>): <subject>`.
3. **Documentação funcional e de ajuda**: sempre que uma **funcionalidade mudar** ou uma
   **nova for criada**, atualizar o arquivo da capacidade em
   `docs/funcionalidades/<módulo>/` e o índice `docs/funcionalidades/README.md`
   (ver seção "Documentação funcional"). Além disso, **criar/atualizar a página de ajuda** em
   `docs/ajuda/<perfil>/` vinculando-a via `funcionalidade: ../../funcionalidades/...`
   (seguir [`docs/ajuda/_template.md`](/home/itaipu/Code/Data/leaflet/docs/ajuda/_template.md)).
   Se não houver página de ajuda aplicável, justificar com **`[ajuda: não se aplica]`** na mensagem do commit.
   Alto nível: descreva a **capacidade de negócio**, não rotas/arquivos/funções.
   Mudanças só de documentação não deployam.
4. **Aprovação**: só pedir PR após a validação visual do usuário (frontend)
   ou a aceite explícito da implementação.
5. **Deploy (sempre que houver código)**: todo ciclo que altere **artefato de
   código** termina com o deploy via Rex (`backend/script/deploy/Rexfile`).
   Mudanças **só de documentação** (`docs/`, `*.md` como `AGENTS.md`/`memory.md`,
   `.opencode/`, comentários) **não deployam** — não há o que sincronizar nos
   containers. O deploy é "as-is" — o working tree local é a fonte de verdade
   (rsync direto). Rodar sempre a partir de `backend/script/deploy`:

   ```bash
   rex prepare                                  # rsync do working tree p/ os 3 hosts
   rex -H <host> deploy_frontend_dev            # (ou a task afetada)
   ```

   Deploy por área alterada:

   | Área alterada | Task |
   |---------------|------|
   | `frontend/edumaps/` | `deploy_frontend_dev` |
   | `backend/` | `deploy_backend_dev` (+ `deploy_minion_dev` se jobs/Minion) |
   | `analysis/edumapsr/` | `deploy_analytics_dev` |
   | `data_pipeline/` | `deploy_db_dev` |
   | `docs/`, `*.md`, `.opencode/` | — (sem deploy) |

   **Atenção**: `deploy_backend_dev` NÃO faz rsync (quem faz é o `prepare`) —
   rodar `rex prepare` antes de qualquer task de código.

   **Master key obrigatória**: `deploy_backend_dev`, `deploy_minion_dev` e
   `deploy_analytics_worker_dev` renderizam as units systemd com
   `EDUMAPS_CONFIG_MASTER_KEY` **do ambiente local de quem roda o `rex`**. Sem
   ela, a unit ficava com a chave vazia e todos os segredos do AppConfig
   (tokens de bot, WhatsApp, chave do Assistente) ficavam ilegíveis, sem aviso.
   Desde a #212 essas tasks **abortam** se a variável estiver vazia. Em dev a
   chave é só de teste e fica fora do repositório
   (`~/.config/edumaps/dev_master_key`, modo 600):
   `export EDUMAPS_CONFIG_MASTER_KEY="$(cat ~/.config/edumaps/dev_master_key)"`.
   Chaves reais só existem no deploy de nuvem.

   **As imagens Docker locais também são parte do deploy.** O `rex` sincroniza
   os contentores LXC; a stack local do `ubaxala` é uma *outra* ambiente, com
   as suas próprias imagens, e `docker compose up` **não as reconstrói**. Um
   ciclo que altere código e fique só pelo Rex deixa o ambiente local a correr
   código antigo, sem qualquer aviso. Os 7 serviços com `build:`:

   | Área alterada | Imagem local a reconstruir |
   |---------------|-----------------------------|
   | `data_pipeline/` | `sqitch` |
   | `backend/` | `backend`, `minion` **e** `minion-analytics` (mesmo contexto de build) |
   | `frontend/` | `frontend` (contexto `./frontend`, app em `frontend/edumaps`) |
   | `analysis/edumapsr/` | `analytic` |
   | `db/` | `db` — **atenção**: o cluster vive em `./pgdata` (bind mount), logo reconstruir a imagem **não** re-executa os scripts de `initdb`. só tem efeito num `pgdata` novo. |
   | `docs/`, `*.md`, `.opencode/` | — (sem imagem) |

   ```bash
   sg docker -c 'docker compose build sqitch backend minion minion-analytics'   # só as afetadas
   sg docker -c 'docker compose up -d'                        # ou: up -d --build
   ```

   Dois modos de falha, ambos medidos, e nenhum deles óbvio:

   - **`sqitch` obsoleto** → `Cannot find change <id> in sqitch.plan`, mensagem
     que **culpa a base de dados e está errada** (plano e registry batem
     certo; o que está velho é a imagem). Detalhe na secção "Database".
   **Duas filas, dois workers (#423)**, como no LXC: o `minion` atende a fila
   `default` (ingestão, alertas, tasks diárias) e o `minion-analytics` a fila
   `analytics` (clustering, Assistente do Censo, relatórios, IVET, perfis).
   Sem o segundo, esses jobs ficam `inactive` para sempre e a tela fica em
   "Processando…". Conferir com
   `SELECT status->'queues' FROM minion_workers` (uma linha por fila).
   O nginx do `frontend` resolve o `backend` pelo DNS do Docker a cada 10 s:
   recriar o `backend` (que pode voltar com outro IP) não exige reiniciar o
   `frontend`. Antes da #423 isso dava 502 até o restart.

   - **`backend`/`minion` obsoletos** → **silencioso**: o contentor arranca
     normal, responde 200, e serve a versão anterior do código. Medido a
     2026-10-03: `Transportes.pm` não existia dentro do contentor com a imagem
     de 4 dias.

   Por isso, depois de um merge que toque código, confirmar que o ambiente local
   corresponde ao `main` — um `md5sum` de um ficheiro characteristico basta:

   ```bash
   sg docker -c 'docker exec edumaps-backend md5sum /opt/edumaps/backend/lib/EduMaps/Ingestion/Job/Transportes.pm'
   md5sum backend/lib/EduMaps/Ingestion/Job/Transportes.pm
   ```

6. **PR + merge (via `gh`) — REGRA OBRIGATÓRIA**: **toda `feat` e `fix`**
   (qualquer artefato de código) entra no repositório **somente** via
   **branch novo → PR → merge**. **NUNCA** dar push direto em `main` com
   feature/fix. Após a aprovação e o deploy validado, criar o pull request para
   `main` com a ferramenta de linha de comando do GitHub:

   ```bash
   git checkout -b <tipo>/<escopo>-<descricao> main   # branch novo: feat/, fix/, refactor/, test/…
   git push -u origin <branch>
   gh pr create --base main --head <branch> --title "<título em PT-BR>" --body "<entregas, testes, validação>"
   gh pr merge <n> --merge --delete-branch   # merge commit (padrão do repositório)
   ```

   - **Permitido em `main` direto (exceção)**: apenas mudanças **só de
     documentação** (`docs/`, `*.md` como `AGENTS.md`/`memory.md`, `.opencode/`,
     comentários) — não são deployáveis e não têm o que "entrar" como feature.
   - **Exceção de infra Docker local (`docker-compose.yml`, `docker/` no
     `ubaxala`)**: são código, então também passam por branch → PR → merge.
   - **Depois do merge: `git checkout main && git fetch origin && git merge --ff-only origin/main`.**
   - **Depois do merge: reconstruir as imagens Docker locais** (ver passo 5,
     "As imagens Docker locais também são parte do deploy"). Isto não é
     opcional nem adiável para o fim do ciclo: um `merge` de `feat`/`fix` que
     deixa a stack local com a imagem anterior produz **duas** armadilhas —
     o `sqitch` a falhar com `Cannot find change ... in sqitch.plan` (culpa a
     base de dados, e a base de dados está bem), e o `backend`/`minion` a
     servir a versão anterior do código **sem dar sinal nenhum**. Se o ambiente
     local não foi atualizado, o PR não está validado.
   - **Mudanças não commitadas e não relacionadas ao trabalho NUNCA entram no PR.**
   - Flag de bloqueio: se por qualquer motivo o fluxo tentar dar push direto em
     `main` com `feat`/`fix`, **parar e notificar** o developer, não seguir.
   - **Urgência não isenta** (CI quebrado, hotfix, incidente): a regra vale
     igual. Um push direto inevitável é uma contingência, não um atalho — nesse
     caso: (a) avisar o developer no mesmo instante, (b) comentar no
     PR/issue **pertencente ao trabalho**, (c) abrir o PR retroativo na
     sequência para registrar o que foi mergeado. Commitar direto e seguir
     como se nada tivesse acontecido é o comportamento proibido.
   - **Registrar a exceção não a torna precedente.** Concessões pontuais já
     dadas (ex.: commits `a13718c`, `83a77c5`, `812f36d` em 2026-10-01, ver
     `memory.md`) não criam precedente para o próximo ciclo.
7. **Memória**: sempre que houver PR criado e/ou merge, atualizar `memory.md`
   (estado, commits, decisões, pendências) e commitar junto.
8. **Nota técnica**: ao fim de cada ciclo de desenvolvimento (tipicamente 1–2
   PRs, ao longo de 1–2 dias), gerar uma nota técnica em
   `docs/new_ideas/implementations_ideas/notas_tecnicas_N.md` (próximo número
   sequencial), documentando o que foi construído e as decisões de design
   relevantes. **Junto dela**, o fechamento do ciclo por público em
   `docs/personas/publicos/ciclos/` (ver "Personas de público"): o mesmo
   ciclo contado do lado do usuário.
   **E o plano de negócios** (`~/Documents/EduMaps/Business-Plan`,
   repositório git separado e local): a skill `plano-de-negocios`, conduzida
   pela persona Estrategista de negócios, atualiza públicos-alvo, plano e
   sumário e cria a versão (commit + tag). Vale também ao fim de cada rodada
   de personas e a cada decisão de negócio do developer.
9. **Notificar (push)**: avisar o developer sobre o andamento via
   `tools/notify/notify.sh` (Telegram; em bloqueios também comenta no
   PR/issue via `gh` → GitHub mobile). Disparar **sempre**:

   | Momento | Comando |
   |---------|---------|
   | fim de **etapa/fase** em implementação longa | `tools/notify/notify.sh --event stage --title "Etapa N/M pronta" --msg "..."` |
   | **bloqueio** esperando permissão do developer | `tools/notify/notify.sh --event blocked --title "..." --msg "..."` |
   | **fim de ciclo** (após merge + memory + nota técnica) | `tools/notify/notify.sh --event done --title "Ciclo concluído" --msg "PR #N mergeado"` |

   O script degrada em silêncio se não configurado (setup em
   `tools/notify/README.md`) — nunca bloqueia o ciclo. Sem `tools/` no
   deploy: scripts locais.

## Ambiente de teste (execução)

- **Autorização concedida**: executar **qualquer comando** neste ambiente de
  teste, incluindo comandos via **SSH da máquina local** para os containers
  LXC (`backend.edumaps`, `database.edumaps`, `analytic.edumaps` — rede LXC com
  hosts `Backend`, `Database`, `Analytic`).
- O deploy é "as-is" (rsync do working tree local), voltado a desenvolvimento
  local — não produção. Sem deploy automático para produção.
