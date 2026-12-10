# Roteiro do deploy do LXC — segunda, 2026-11-16

O LXC está fora do ar desde 2026-11-03. Tudo o que entrou no `main` desde então
foi validado só no Docker local e vai ao LXC de uma vez. Este roteiro junta a
fila espalhada pelo `memory.md` e pelas notas técnicas 165–198, na ordem em que
deve correr.

Rodar sempre a partir de `backend/script/deploy`, com o working tree em `main`
limpo e atualizado (o deploy é rsync do working tree).

## 0. Antes de começar

```bash
cd ~/Code/Data/leaflet
git checkout main && git fetch origin && git merge --ff-only origin/main
git status --short                       # vazio: nada local entra no rsync
gh run list --branch main --limit 3      # CI do SHA mais novo verde
export EDUMAPS_CONFIG_MASTER_KEY="$(cat ~/.config/edumaps/dev_master_key)"
cd backend/script/deploy
```

- [ ] Os três hosts respondem (são aliases do `~/.ssh/config`, sem DNS; conferências de HTTP vão por `ssh`): `ssh root@backend.edumaps true`,
      `ssh root@database.edumaps true`, `ssh root@analytic.edumaps true`.
- [ ] **Banco certo:** o backend fala com `172.19.198.3` (`database.edumaps`),
      não com o `database.dev`:
      `ssh root@backend.edumaps 'ss -tnp | grep :5432'`.
- [ ] Disco do banco: a recarga de ES/MG (passo 6) ocupa ~1 GB.
      `ssh root@database.edumaps 'df -h /var/lib/postgresql'`.
- [ ] Estado do serviço R, em `failed` desde 31/10 na última vez que foi
      visto: `ssh root@analytic.edumaps 'systemctl status edumaps-analytic --no-pager'`.
      O `deploy_analytics_dev` do passo 5 o reinstala; anotar o estado antes.

## 1. Sincronizar

```bash
rex prepare
```

## 2. Banco — `deploy_db_dev`

Ver o que falta antes de aplicar:

```bash
ssh root@database.edumaps "sudo -u postgres psql edumaps_dev -Atc \
  \"SELECT change FROM sqitch.changes ORDER BY committed_at DESC LIMIT 5\""
```

⚠️ Não usar `sqitch status` sem alvo: o target padrão do `sqitch.conf` é
`dev_super` (`ubatexu.lan:5432`, o `database.dev`), **outra base**. O registry
consultado acima é o do banco que o backend usa.

Changes esperadas como pendentes (as do plano desde 2026-11-02; o
`gestores_email_unico_sem_caixa` já foi aplicado no LXC, e outras do dia 02 podem
já estar lá — o registry é quem diz):

| Change | Origem |
|---|---|
| `gestores_senha_argon2id`, `auth_falhas`, `gestor_senha_redefinicao` | #334–#336 (login) |
| `auth_falhas_canais`, `sessoes_token_hash`, `leitor_sem_tabelas_sensiveis` | PR #340/#341 |
| `auth_falhas_telegram`, `leitor_grants_explicitos` | PR #343/#345 |
| `staging_schema` | PR #353 |
| `antt_acidente_geolocalizacao`, `antt_sem_fonte` | #168 (ANTT) |
| `planos_gestao`, `planos_indicadores`, `planos_alertas`, `planos_evidencias`, `planos_base_oficial` | épico #368 |
| `rede_acesso`, `planos_custo_executado` | #375 (visão da rede) |
| `inep_rendimento_distorcao` | #376 |
| `idempotencia` | #416 |
| `analytics_cluster_execucoes` | #427 |
| `escolas_scores_diversidade_esp` | #459 (recria `clean.mv_escolas_scores`; ver §6, passo 3) |
| `escolas_scores_versao` | #462 (só o COMMENT da `clean.mv_escolas_scores`, com `VERSÃO indices-v2`; sem recálculo) |
| `escolas_scores_sem_registro` | #467 (recria `clean.mv_escolas_scores`: índice `NULL` sem registro de matrículas/docentes/gestores, `VERSÃO indices-v3`; ver §6, passo 3) |
| `escolas_scores_cor_declarada` | #471 (recria `clean.mv_escolas_scores`: parte racial da diversidade sobre as matrículas com cor declarada, `VERSÃO indices-v4`; ver §6, passo 3) |
| `escolas_scores_turnos` | #473 (recria `clean.mv_escolas_scores`: alunos por sala e por turno na capacidade de atendimento, `VERSÃO indices-v5`; ver §6, passo 3) |
| `escolas_scores_gestora` | #475 (recria `clean.mv_escolas_scores`: capacidade gestora com partes vazias sem matrícula e nas privadas, `VERSÃO indices-v6`; ver §6, passo 3) |
| `rede_escolas_ativas` | #479 (recria `analytics.mv_rede_escolas` só com as escolas em funcionamento; a comparação de redes soma ~180,5 mil escolas no Brasil) |
| `school_embedding_l2` | #487 (troca o índice HNSW de `analytics.school_embedding` do cosseno para `vector_l2_ops`; leva alguns minutos com ~178 mil vetores; os vetores não mudam) |
| `ranking_escola_empates` | #506 (colunas `empate_municipio/estado/nacional` em `analytics.ranking_escola`; vazias até o `ranking.pl` do §6) |
| `rede_escolas_creche_pre` | #516 (recria `analytics.mv_rede_escolas` com `matriculas_creche` e `matriculas_pre`; a coluna da infantil fica) |
| `rede_escolas_conveniadas` | #518 (recria `analytics.mv_rede_escolas` com `escolas_conveniadas`, `matriculas_creche_conveniada` e `matriculas_pre_conveniada`) |
| `docentes_formacao_continuada_rotulos` | #522 (só comentários: as 19 colunas `qt_doc_bas_espec_*` como formação continuada, não especialização; sem recálculo) |
| `escolas_scores_vinculo` | #524 (recria `clean.mv_escolas_scores`: capacitação docente com os concursados vazios nas privadas, peso redistribuído, `VERSÃO indices-v7`; comentários curtos em `school_indicators`; ver §6, passo 3. No Postgres do Docker local precisou de `PGOPTIONS="-c max_parallel_workers_per_gather=0"`: a consulta paralela estourou o `/dev/shm` de 64 MB) |
| `populacao_idade_censo2022` | #533 (visão `clean.populacao_idade` sobre `clean.ibge_agregados`, vazia até a carga `IBGEPopulacaoIdade` do §6; comentário de origem nas `faixa_*` de `clean.populacao_municipal`) |
| `remuneracao_nomes_utf8` | #536 (repara os nomes da folha do SIOPE codificados duas vezes na fonte: decodifica, recupera a letra perdida pelo CPF e marca o resto com "?"; sem revert de dado) |
| `rede_escolas_df` | #545 (recria `analytics.mv_rede_escolas`: no DF, as privadas conveniadas com o governo distrital, esfera estadual, contam como conveniadas. No Docker local precisou de `PGOPTIONS="-c max_parallel_workers_per_gather=0"`) |

```bash
rex -H database.edumaps deploy_db_dev
ssh root@database.edumaps "sudo -u postgres psql edumaps_dev -Atc \
  \"SELECT change FROM sqitch.changes ORDER BY committed_at DESC LIMIT 5\""
```

- [ ] A última change do registry é `rede_escolas_df` (#545; antes `remuneracao_nomes_utf8`, #536) e o `deploy_db_dev` não
      reportou erro. `psql edumaps_dev -f verify/rede_escolas_df.sql` (falha se as conveniadas do DF na MV não baterem com o Censo). `psql edumaps_dev -f verify/remuneracao_nomes_utf8.sql` (falha se algum nome da folha ainda tiver "Ã"/"Â" seguido de byte de continuação ou "ÿ"). `psql edumaps_dev -f verify/populacao_idade_censo2022.sql` (falha sem a visão `clean.populacao_idade`, sem o GRANT ao `edumaps_leitor` ou sem o comentário de origem nas `faixa_*`). Conferir as seis últimas pelos verifies:
      `psql edumaps_dev -f verify/escolas_scores_diversidade_esp.sql` (falha se a MV ainda somar os turnos) e
      `psql edumaps_dev -f verify/escolas_scores_versao.sql` (falha se o COMMENT da MV não trouxer `indices-vN`) e
      `psql edumaps_dev -f verify/escolas_scores_sem_registro.sql` (falha se houver 0 onde falta o registro ou sem `indices-v3` ou posterior) e
      `psql edumaps_dev -f verify/escolas_scores_cor_declarada.sql` (falha se a diversidade não bater com a fórmula da `indices-v4`) e
      `psql edumaps_dev -f verify/escolas_scores_turnos.sql` (falha se o atendimento não bater com a fórmula da `indices-v5`) e
      `psql edumaps_dev -f verify/escolas_scores_gestora.sql` (falha se a capacidade gestora não bater com a fórmula da `indices-v6`) e
      `psql edumaps_dev -f verify/rede_escolas_ativas.sql` (falha se a comparação de redes contar escola fora de funcionamento) e
      `psql edumaps_dev -f verify/school_embedding_l2.sql` (falha se o índice das escolas semelhantes não for `vector_l2_ops`) e
      `psql edumaps_dev -f verify/ranking_escola_empates.sql` (falha se faltar alguma das três colunas de empate) e
      `psql edumaps_dev -f verify/rede_escolas_creche_pre.sql` (falha se faltar creche ou pré-escola, ou se as duas não somarem a infantil) e
      `psql edumaps_dev -f verify/rede_escolas_conveniadas.sql` (falha se faltar coluna, se uma rede pública tiver conveniadas ou se as conveniadas passarem dos totais) e
      `psql edumaps_dev -f verify/docentes_formacao_continuada_rotulos.sql` (falha se um comentário de `qt_doc_bas_espec_*` ainda disser especialização) e
      `psql edumaps_dev -f verify/escolas_scores_vinculo.sql` (falha se a capacitação docente não bater com a fórmula da `indices-v7` ou faltar comentário da #524).
- [ ] Não rodar `sqitch verify` global: o registry do LXC dá ~45 "Out of
      order" históricos (ver AGENTS.md). Para conferir uma change, rodar o
      `verify/<change>.sql` dela no banco.
- 🔴 Se algo falhar: **nada de `sqitch revert` sem `--to`**. Parar e
  investigar; correção de change deployada é change nova.

## 3. Backend e minion

```bash
rex -H backend.edumaps deploy_backend_dev
rex -H backend.edumaps deploy_minion_dev
```

O que entra: login com Argon2id e limites, sessão com hash, proxy confiável,
planos de gestão, visão da rede, INEP, idempotência (#416), embeddings diários
(#413), as tasks diárias novas, as escolas semelhantes com etapa em comum e a
chave de cache do perfil com a regra dos sinais (#421), e o financeiro com
`ausencia`/`cobertura` sem o vazamento da folha da secretaria (#422).
A busca por município com código IBGE e a ordem das sugestões (#431).
O IVET com o motivo de ficar sem número (`blocos_faltando`) e a versão
citável em `/fontes` (#489).
A folha contada pela pessoa e um ano por vez no painel financeiro, e o bloco
de remuneração da base de análise (#491).

O `cpanfile` não pede mais o PDL (#419). O PDL já instalado no host pode
ficar: nada mais o carrega, e não é preciso desinstalar.

- [ ] md5 de um arquivo característico igual ao local:
      ```bash
      ssh root@backend.edumaps md5sum /opt/edumaps/backend/lib/EduMaps/Plugin/Idempotencia.pm
      md5sum ../../lib/EduMaps/Plugin/Idempotencia.pm
      ```
- [ ] Serviços de pé ~30 s depois (o md5 não pega worker que caiu):
      `ssh root@backend.edumaps 'systemctl is-active edumaps-web edumaps-minion edumaps-minion-analytics'`.
- [ ] As tasks diárias se agendaram sozinhas no boot do worker
      (`planos_alertas`, `planos_oficiais` 06:00, `refresh_school_embeddings`
      05:00): no painel do Minion ou
      ```bash
      ssh root@database.edumaps "sudo -u postgres psql edumaps_dev -c \
        \"SELECT task, state, delayed FROM minion_jobs WHERE task IN \
        ('planos_alertas','planos_oficiais','refresh_school_embeddings') \
        AND state IN ('inactive','active') ORDER BY task\""
      ``` Um job `inactive` por
      task, com `delayed` na próxima janela.
- [ ] API responde: `ssh root@backend.edumaps 'curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:3000/api/school/11000023/ivet'`
      → 200 (o backend do LXC escuta na **3000**, não na 3010 do Docker).
- [ ] A mesma resposta traz `blocos_faltando` (lista vazia se a escola tem C,
      D e E), #489.
- [ ] Folha (#491): `curl -s http://127.0.0.1:3000/api/school/51037343/finance?ano=2025`
      traz `ano`, `anos` e `periodo` (12 meses, se o LXC tiver a folha de
      Cuiabá), e `/api/base-analise/csv?uf=MT&codigo_ibge=5103403&blocos=remuneracao`
      sai como `…-siope<ano>.csv`, com `prof_magisterio` … `meses_folha`.

## 4. Frontend

```bash
rex -H backend.edumaps deploy_frontend_dev
```

Leva o template novo do nginx (só a SPA e `/api/`, PR #344), as travas de
envio (#415/#416), planos, visão da rede e documento da rede, os totais das
roscas e o "menor é melhor" (#421) e a ausência no financeiro e na folha
(#422), os menus dos gráficos em PT-BR e a página de Análises sem jargão
(#431), a página `/fontes` e o selo de fonte (#428) e a página `/ranking` (#430, com o salto atípico, o mínimo e a ordem da #437, o porte do município da #439 e a região da #445; conferir que `/api/ranking/redes?indicador=ideb_anos_iniciais&regiao=NE` responde 200; o CSV baixado traz `recorte`, #448; e `&destaque=3205309` traz o bloco `destaque`, #449; o CSV de redes traz `posicao_valor` e `posicao_variacao`, #453; `/api/ranking/escolas?codigo_ibge=2204402&indicador=infraestrutura_basica` traz `faltam` e `indicador.metodo`, #457; com `indicador=diversidade_discente`, `indicador.versao = indices-v7` (#524); `GET /api/cluster/presets` traz `etapa_filter` e `etapas` no `desempenho`, e `POST /api/task/cluster` com `preset=desempenho` sem `etapa` responde 400, #481; `/api/school/<inep>/profile` traz `metadata.regra_sinais = 4`, `ideb_comparacao = mesma_etapa` e a tabela `ideb_por_etapa`, e `/api/network/<ibge>/profile` traz `ideb_anos_iniciais` … `nota_ensino_medio` no lugar de `ideb_observado`, #483; `/api/school/<inep>/evolution` traz o SAEB com `etapa` e `variacao` nula nas séries de uma edição, #485, `/api/school/29445906/panel/info` traz em `similar_schools` a `distancia` em pontos e as seis `notas` de cada vizinha, com a 29398037 em primeiro (a 1,56 ponto), #487, e `/api/fontes` termina nas entradas `indices_edumaps` (#462 e #467) e `ivet_edumaps`, com `versao = ivet-v1.9` e dez versões no histórico (#489, #524); no painel de uma escola sem isócrona (Sul, Centro-Oeste ou Norte) o IVET diz "ainda não pode ser calculado: faltam os blocos C (acesso)…" e mostra os blocos medidos, e os rótulos de D a G são Saúde, Segurança, Meio ambiente e Recursos, #489; `/api/ranking/escolas?codigo_ibge=2927408&indicador=capacitacao_docente` sem escola com valor 0 vinda de centro de atendimento, cerca de 1.410 escolas, #467) e a página `/base-analise` (#439, com os avisos da #444; conferir que `/api/base-analise/csv?uf=AC&blocos=porte` responde 200 com `base-analise-AC-censo<ano>.csv` e a coluna `regiao` depois de `uf`, #448; com `blocos=infraestrutura`, as colunas `in_*_inexistente` e, na identificação, `latitude`/`longitude`, #452; com `blocos=etapas`, as colunas `oferece_*`, #461; com `blocos=indices`, o arquivo `base-analise-AC-censo<ano>-indices-v3.csv` com as seis colunas `indice_*` e `versao_indice`, #465; agora `-indices-v7.csv` (#524), com célula vazia na escola sem registro, #467, e as partes da diversidade (`diversidade_racial` … `prop_eja`) no fim do bloco, #471, seguidas das do atendimento (`alunos_sala_turno` … `alimentacao`), #473, e das da capacidade gestora (`gestores_formacao` … `prop_acesso_cargo_selecao`, vazia nas privadas), #475, e das da infraestrutura e da sustentabilidade (`infra_basico` … `educacao_ambiental`), #477; com `blocos=docencia`, as colunas `prop_superior`, `prop_pos_graduacao` e `prop_formacao_continuada` no fim do bloco, vazias nas escolas sem docentes, #469). O `frontend/nginx.conf` do #423 é só da stack Docker; o LXC usa o
template do Rexfile.

- [ ] O bundle novo está no ar: a chave de envio está nele.
      `ssh root@backend.edumaps 'grep -l Idempotency-Key /var/www/edumaps-frontend/assets/*.js'`.
- [ ] nginx só com as rotas em uso:
      `ssh root@backend.edumaps 'grep -c analytic-api /etc/nginx/sites-available/edumaps-frontend.conf'`
      → 0, e `ssh root@backend.edumaps 'curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1/analytic-api/health'`
      → não 200.
- [ ] Na tela (`http://ubatexu.lan:8080`): login de gestor, um plano, a visão
      da rede. Um duplo clique em "Salvar meta" cria uma meta só.

## 5. Motor analítico — `deploy_analytics_dev`

```bash
rex -H analytic.edumaps deploy_analytics_dev
```

Leva `ivet-v1.3` (acesso em log, #295/PR #362) e a instalação completa das
dependências do `DESCRIPTION` (#363: o deploy falha se faltar alguma; o Rexfile
já instala `libsodium-dev` e `libuv1-dev`), mais os sinais de atenção v2 do
perfil da escola (#421). O cache antigo do perfil é ignorado sozinho
(`regra_sinais` diferente; agora 9, com os concursados sem comparação e com o motivo na privada, #527; a 8 trouxe os concursados vazios nas privadas, #524; a 7 trouxe "sem formação continuada" no lugar de "sem especialização", #522; a 6 trouxe o grupo de referência pelo contexto, as
30 escolas do município mais parecidas, e o INSE sem sinal, #493; as escolas
similares pelo mesmo contexto, no município inteiro, #495).
O agrupamento passa a guardar cada execução (#427): o motor grava em
`analytics.cluster_atribuicoes` com o mesmo usuário do banco que já grava
`analytics.clustering_metadata`; conferir com um agrupamento de teste na tela
(caixa **Universo** e **Baixar CSV**; o arquivo sai como
`agrupamento-censo<ano>-ideb<ano>-<run_id>.csv`, com as colunas `ano_censo` e
`ano_ideb`, #438).

- [ ] `ssh root@analytic.edumaps 'systemctl is-active edumaps-analytic'`.
- [ ] Perfil com o grupo pelo contexto (#493): `curl -s http://127.0.0.1:3000/api/school/29445906/profile`
      no backend traz `metadata.regra_sinais = 9` (#527), `cluster_source = contexto_municipio`,
      `cluster_size = 30` e nenhum sinal `inse`.
- [ ] Similares do perfil pelo contexto (#495): no mesmo perfil,
      `metadata.peers_source = contexto_municipio` e até 10 `tables.peers`
      com `similarity` ≥ 0,7.
- [ ] Perfil da rede (#497): `curl -s 'http://127.0.0.1:3000/api/network/2927408/profile?tp_dependencia=3'`
      no backend traz `metadata.referencia_rotulo = "Brasil, redes municipais"`, `n_brasil`
      preenchido e grupos `INSE Nível …`/`Sem INSE` em `tables.clusters` (nenhum
      "Sem cluster"); o cache antigo cai sozinho (chave `versao = 4`).
- [ ] Ranking de redes (#499): `curl -s 'http://127.0.0.1:3000/api/ranking/redes?indicador=ideb_anos_iniciais&uf=PA'`
      traz `variacao_regra = "mesmas_escolas"` e `escolas_variacao` em cada rede;
      São Sebastião da Boa Vista (1507706) com variação perto de +0,03 e sem salto atípico.
- [ ] Lista de escolas pelo IDEB (#503): `curl -s 'http://127.0.0.1:3000/api/ranking/escolas?indicador=ideb_anos_iniciais&codigo_ibge=2927408'`
      traz `cobertura` (oferecem ~794, públicas ~282, privadas ~512) e `indicador.metodo`
      com "não é aleatória"; `total` sem escolas fora de funcionamento (~247).
- [ ] Posição da escola com empate (#506), depois do `ranking.pl` do §6:
      `curl -s 'http://127.0.0.1:3000/api/school/29422620/ranking?indicador=sustentabilidade&national=1'`
      traz `empate` (~52.164 no nacional) e `percentil` 0 nos três escopos; o IDEB anos
      iniciais da 29190231 dá "1º de ~247" no município, sem escolas fora de funcionamento.
- [ ] Ranking de redes só com escolas em funcionamento (#508):
      `curl -s 'http://127.0.0.1:3000/api/ranking/redes?indicador=ideb_anos_iniciais&uf=MG'`
      traz `ano_censo` e `escolas_fora` (~13); Mário Campos (3140159) com média 6,35,
      4 escolas e `escolas_fora` = 1, perto de 68º de 298.
- [ ] Painel público da escola (#510):
      `curl -s 'http://127.0.0.1:3000/api/school/29190231/panel/info'` traz `escola.matriculas`
      = 285, `ano_censo`, `etapas.pre_escola` = 1 e `infraestrutura` como objeto (com `detalhe`);
      a 29211999 (Abaíra) com `esgoto` = 1 e `detalhe.esgoto` = "outra_solucao",
      `quadra_esportes` e `acessibilidade` = 1.
- [ ] Folha da base por UF (#512):
      `curl -s 'http://127.0.0.1:3000/api/base-analise?uf=SP'` traz `folha.padrao` = o último ano
      completo da UF e `folha.municipios` com os anos e os meses; o CSV de uma UF com folha traz
      `prof_magisterio_mes` e `aux_educacional`; `/api/fontes` traz `cobertura` no SIOPE.
- [ ] Aviso de anos na base (#514):
      `curl -s 'http://127.0.0.1:3000/api/base-analise/dicionario?uf=BA&blocos=desempenho,inse'`
      traz em `ano_ideb` "cruzada com o Censo Escolar 2025 (dois anos depois)" e em `ano_inse`
      "a mesma do IDEB".
- [ ] Matrículas na base e creche/pré nas redes (#516):
      o CSV de `curl -s 'http://127.0.0.1:3000/api/base-analise/csv?uf=BA&blocos=matriculas'` traz
      `mat_basica` a `mat_integral`; `curl -s 'http://127.0.0.1:3000/api/network/2927408/summary'`
      traz `matriculas_creche` e `matriculas_pre` na rede municipal de Salvador (~8,3 mil e ~14,3 mil).
- [ ] Conveniadas na base e nas redes (#518):
      `curl -s 'http://127.0.0.1:3000/api/network/3516200/summary'` traz, na rede privada de Franca,
      `escolas_conveniadas` 82 e `matriculas_creche_conveniada` 7758; o dicionário de
      `curl -s 'http://127.0.0.1:3000/api/base-analise/dicionario?uf=SP&blocos=parceria'` traz
      `parceria_poder_publico`, `parceria_esfera` e `categoria_privada`.
- [ ] Teto das conveniadas (#520, sem change nova):
      `curl -s 'http://127.0.0.1:3000/api/base-analise/dicionario?uf=SP&blocos=parceria' | grep -c 'não a vaga'`
      → 1; a nota da comparação de redes de Franca diz "o máximo da oferta pública".
- [ ] Sem formação continuada (#522, change `docentes_formacao_continuada_rotulos`):
      `curl -s 'http://127.0.0.1:3000/api/base-analise/dicionario?uf=SP&blocos=docencia' | grep -c '^prop_sem_formacao_continuada;'`
      → 1 e `grep -c '^prop_sem_especializacao;'` → 0; o perfil da rede de Franca diz
      "Docentes sem formação continuada" (cache do perfil da rede na `versao` 6, #524).
- [ ] Concursados vazios nas privadas (#524, change `escolas_scores_vinculo`):
      `curl -s 'http://127.0.0.1:3000/api/ranking/escolas?codigo_ibge=3516200&indicador=capacitacao_docente'`
      traz `indicador.versao = indices-v7` e, das 136 privadas de Franca, cerca de 108 na metade de baixo
      (eram 116); o CSV de uma execução de agrupamento com o conjunto docência traz
      `prop_sem_formacao_continuada`, e a caixa Universo conta as privadas sem dado de concursados.
      Depois do `ranking.pl`, rodar `school_profile_refresh.sh` (a referência do perfil passa a ter
      `prop_efetivos` vazio na rede 4).
- [ ] Rótulos curtos e privada sem comparação (#526 e #527, sem change nova): no agrupamento, os
      indicadores escolhidos aparecem com o nome curto; `curl -s http://127.0.0.1:3000/api/school/35004827/profile`
      traz, na linha `prop_efetivos`, `brasil` nulo e a `nota` "Não se aplica à rede privada…".
- [ ] Docentes por etapa (#529, sem change nova):
      `curl -s 'http://127.0.0.1:3000/api/base-analise/csv?uf=SP&codigo_ibge=3516200&blocos=docencia' | head -1`
      termina em `qt_docentes_infantil;qt_docentes_ai;qt_docentes_af;qt_docentes_em` (antes das colunas de versão).
- [ ] CEP, bairro e endereço (#531, sem change nova):
      `curl -s 'http://127.0.0.1:3000/api/base-analise/csv?uf=SP&codigo_ibge=3516200&blocos=porte' | head -2`
      traz `longitude;cep;bairro;endereco` (a identificação sai sempre), e o CEP vem como `00000-000` (ex.: `14404-110`).
- [ ] Taxa de atendimento da educação infantil (#533, change `populacao_idade_censo2022`), depois da carga do §6:
      `curl -s http://127.0.0.1:3000/api/network/3516200/summary` traz `populacao_0_3 = 15862`, `populacao_4_5 = 9094` e
      `ano_populacao_idade = 2022` em toda rede; o CSV da base com `blocos=porte` traz `populacao_0_3;populacao_4_5` depois de
      `porte_municipio` e termina em `ano_populacao_idade`; `/api/fontes` traz o cartão `ibge_populacao_idade`.
- [ ] Taxa de atendimento no ranking de redes (#535, sem change nova), depois da carga do §6:
      `curl -s 'http://127.0.0.1:3000/api/ranking/redes?indicador=atendimento_creche&uf=MT&destaque=5103403'` traz
      `tipo = atendimento`, `total = 141`, `meta.abaixo = 116` e o destaque de Cuiabá na posição 101; na tela,
      `/ranking?aba=redes&indicador=atendimento_creche&uf=MT` abre com menor primeiro.
- [ ] Fontes do ranking pelo indicador (#539, sem change nova): nessa tela, o rodapé "Fonte:" cita o Censo Escolar, a
      estimativa da população e a "População por idade (Censo Demográfico) 2022", sem IDEB nem INSE;
      `/api/fontes` traz `ranking_atendimento` em `censo`, `ibge_populacao` e `ibge_populacao_idade`.
- [ ] Posição da escola sem verde fixo (#541, só frontend): no painel de uma escola (ex.: `/escola/panel?inep=51038510`),
      "Acima de X%" sai em cinza, e o empate no 1º lugar aparece como "1º lugar, dividido com N escolas com o mesmo valor".
- [ ] Sinal de atenção com os números (#542, só frontend): no perfil de uma escola com sinal (ex.: `/escola/perfil?inep=51038510`),
      o sinal diz o valor da escola, "metade tem…" das parecidas e se está melhor ou pior que o município e o Brasil, sem "quartil".
- [ ] Rede distrital do DF (#545, change `rede_escolas_df`): `curl -s 'http://127.0.0.1:3000/api/ranking/redes?indicador=atendimento_creche&uf=DF'`
      traz `rede_local = distrital`, `matriculas_municipal = 149`, `matriculas_conveniadas = 24570` e `teto` perto de 0,19
      (com a carga do §6); MT continua com `meta.abaixo = 116`.
- [ ] Vagas que faltam para a meta (#547, sem change nova): `curl -s 'http://127.0.0.1:3000/api/ranking/redes?indicador=atendimento_creche&regiao=NE'`
      traz `meta.vagas_faltam` perto de 405.893; na comparação de redes de Vitória de Santo Antão (2616407), 2.026 vagas de creche e 494 de pré-escola.
- [ ] Taxa bruta de matrícula (#549, sem change nova): o rótulo do indicador em `/api/ranking/redes?indicador=atendimento_creche&uf=PE`
      é "Creche (0 a 3 anos): taxa bruta de matrícula"; a tela diz "abaixo de 50%" e traz o aviso de que não é o indicador oficial.
- [ ] Fontes no CSV do ranking (#550, só frontend): na página `/ranking?aba=redes&uf=PE&indicador=atendimento_creche`,
      o "Baixar CSV" traz as colunas `fontes` (Censo Escolar, estimativa e população por idade, com a data da carga) e `fontes_links`.
- [ ] Folha por fonte de recurso (#553, sem change nova): `curl -s http://127.0.0.1:3000/api/school/35010919/finance | jq .por_fonte`
      (Secretaria de Taubaté, 2026) traz `fundeb_70` perto de 137,5 mi e `fundeb_30` perto de 25,7 mi; o painel
      `/escola/financeiro?inep=35010919` mostra o cartão "Por fonte de recurso" com o aviso do mínimo legal; a base de Ubatuba
      (bloco Remuneração, 2026) traz `gasto_fundeb_70_ano` em reais inteiros, sem notação científica.
- [ ] Fechamento da folha (#554, sem change nova): `curl -s 'http://127.0.0.1:3000/api/base-analise?uf=SP&codigo_ibge=3555406' | jq '.folha.municipios[].anos[].fechamento'`
      traz, em Ubatuba 2026, `total` perto de 67,7 mi, `escolas_base` 55,6 mi, `secretaria` 11,8 mi e a escola 35659605 em `fora`;
      `curl -s http://127.0.0.1:3000/api/city/3555406/payroll/overall` diz "São Paulo".
- [ ] Mês com a folha pela metade (#557, sem change nova): `curl -s 'http://127.0.0.1:3000/api/school/51171805/finance?ano=2025' | jq '[.meses_incompletos[].nome]'`
      dá `["setembro","outubro"]`; `/fontes` mostra "2025 (12 meses (setembro e outubro incompletos), 167 escolas)" em Cuiabá
      (se a folha do LXC for a mesma do local).
- [ ] Meses por escola e da Secretaria (#558, sem change nova): `/fontes` mostra Cuiabá "2026 (por escola só em janeiro e
      fevereiro; de março a agosto, só o total da Secretaria; …)" e o painel `/escola/financeiro?inep=51171805` (2026) avisa
      "De março a agosto de 2026, o município declarou a folha só no total da Secretaria" (se a folha do LXC for a mesma do local).
- [ ] Gasto dos meses completos (#561, sem change nova): o CSV da base de Cuiabá (rede municipal, bloco Remuneração, 2025)
      traz `meses_completos` = 10 e, na escola 51171805, `gasto_pessoal_meses_completos` perto de 4.308.886 (se a folha do LXC
      for a mesma do local).
- [ ] Salário base e piso (#563, sem change nova): o CSV da base de Alta Floresta D'Oeste (RO, rede municipal, Remuneração,
      2024) traz `piso_magisterio_ano` = 4580,57 e a soma de `prof_magisterio_base_abaixo_piso` = 45 (se a folha do LXC for a
      mesma do local).
- [ ] Registro da carga da folha (#564, sem change nova; inclui `deploy_minion_dev`): antes de recarregar, `/fontes`
      diz "carga não registrada" em todos; recarregar um município (ex.: Ubatuba 2026, com permissão) e conferir
      `psql edumaps_dev -Atc "SELECT jsonb_array_length(raw_manifest) FROM clean.import_metadata WHERE table_name = 'clean.remuneracao_municipal'"`
      e "carga em <data>" em `/fontes`.
- [ ] Docentes do Censo ao lado da folha (#567, sem change nova): `curl -s http://127.0.0.1:3000/api/school/35070212/finance | jq .docentes`
      traz `folha_ano` 36, `censo.docentes` 62 e `municipio.avisar` true (se a folha do LXC for a mesma do local); o painel
      `/escola/financeiro?inep=35070212` mostra "Docentes na folha" e o aviso da Secretaria.
- [ ] Meses em vez de competências (#568, só frontend): o painel `/escola/financeiro?inep=35070212` diz "Meses com folha" e
      "No último mês (…)", sem "competência", e a nota da soma das categorias quando passa do total.
- [ ] Salário da rede inteira (#571, sem change nova): `curl -s http://127.0.0.1:3000/api/school/35010919/finance | jq .salario_rede`
      (Secretaria de Taubaté) traz `total` 6975, `base` 2669 e `carga_comum` 18 (se a folha do LXC for a mesma do local).
- [ ] Carga que não parece em horas (#572, sem change nova): `curl -s http://127.0.0.1:3000/api/school/35010919/finance | jq .salario_rede.carga_suspeita`
      dá true (Taubaté, carga 18); o CSV da base de Ubatuba traz `carga_comum_municipio` = 31 e o salário por 40 horas preenchido.
- [ ] Piso na rede inteira (#575, sem change nova): `curl -s 'http://127.0.0.1:3000/api/base-analise?uf=MT&codigo_ibge=5103403' | jq '[.folha.municipios[].anos[].salario_magisterio.abaixo_piso]'`
      dá `[1559, 6]` (2026, 2025; se a folha do LXC for a mesma do local); o mesmo pedido leva poucos segundos, não 30.
- [ ] Aviso do mês incompleto com a carga (#576, sem change nova): sem recarga no LXC, o aviso mantém "pode ser a
      declaração ou a carga"; depois de recarregar Cuiabá 2025 (com permissão), o painel `/escola/financeiro?inep=51171805`
      (2025) diz "A planilha do SIOPE baixada em <data> traz estes meses assim".
- [ ] Fundeb da folha inteira e folha por município (#579, #580, sem change nova): `curl -s 'http://127.0.0.1:3000/api/base-analise/folha-municipios.csv?uf=SP'`
      traz Taubaté e Ubatuba com 26 colunas (Ubatuba: `fundeb_70` 63980190); a tela da base de SP mostra "Pela fonte: 94,5%…" e o link.
- [ ] Aviso de anos com a folha (#583, só frontend): a tela da base de Cuiabá com Desempenho e Remuneração (folha 2025)
      diz "A folha do SIOPE é de 2025, dois anos depois do IDEB (2023)".
- [ ] Folha do total da Secretaria (#585, sem change nova): `curl -s -o /dev/null -w "%{http_code}\n" 'http://127.0.0.1:3000/api/school/51171805/payroll/secretaria?date=04-2026'`
      dá 200 (se a folha do LXC for a mesma do local); a página `/escola/payroll?inep=51171805&date=04-2026&secretaria=1` pagina de 100.
- [ ] Salário da escola ao lado da rede (#589, sem change nova): o painel `/escola/financeiro?inep=35070212` mostra "Nesta escola
      em 2026: … 24% acima da rede no salário total" (se a folha do LXC for a mesma do local).
- [ ] Listagem de redes (#593, sem change nova): o admin abre `/admin/rede` e a lista de contas carrega (sem 404).
- [ ] Salário da rede em matviews (#595, **change nova** `analytics_salario_rede`: `deploy_db_dev`, depois `deploy_backend_dev` e `deploy_minion_dev`):
      `psql edumaps_dev -Atc "SELECT count(*) FROM analytics.mv_salario_rede"` > 0 e a base `/base-analise?uf=MT` responde em menos tempo que antes.
- [ ] Piso por situação (#597, **change nova** `analytics_salario_rede_situacao`: `deploy_db_dev`, depois `deploy_backend_dev`, `deploy_minion_dev` e `deploy_frontend_dev`):
      `psql edumaps_dev -Atc "SELECT situacao, sum(n) FROM analytics.mv_salario_rede_md GROUP BY 1"` lista efetivo/temporario/outros, e o painel da Secretaria de Cuiabá diz "Deles, … temporários e … efetivos".
- [ ] Marca do piso na folha (#598, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`): a página
      `/escola/payroll?inep=51171805&date=04-2026&secretaria=1` diz quantos ficam abaixo do piso no ano e filtra por situação (se a folha do LXC for a mesma do local).
- [ ] Lista do ano do piso (#601/#602, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      `curl -s "$API/api/city/5103403/piso?ano=2026" | jq .total` dá o mesmo número do painel da Secretaria de Cuiabá, e `/municipio/piso?ibge=5103403&ano=2026` baixa o CSV.
- [ ] Folha que não se compara (#604, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      o painel da rede de Cuiabá em 2026 diz "A folha de 2026 não se compara à de 2025" (se o LXC tiver as folhas de 2025 e 2026), e a folha por município de MT tem a coluna `comparavel_ano_anterior`.
- [ ] Custo até o piso (#605/#606/#607, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      a frase do piso do painel da rede de Cuiabá diz "Para pôr todos no piso proporcional à carga, faltam … por mês", e o CSV da lista do ano tem `base_mensal_tipica`, `piso_proporcional` e `diferenca_mensal`.
- [ ] Painel da rede com toda a folha (#610, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      `/escola/financeiro?inep=51091194` em 2025 soma toda a folha de Cuiabá (≈ R$ 489,5 mi, se a folha do LXC for a mesma do local) e diz quanto está na Secretaria; "Ver folha completa" abre a folha do mês com a coluna "Onde".
- [ ] A folha e o Fundeb (#611, sem change nova: `deploy_backend_dev`, `deploy_frontend_dev` e a carga
      `perl ingestion_runner.pl --job=SICONFI --arg uf=MT --arg dca --arg exercicio=2025` (e 2024)):
      `psql edumaps_dev -Atc "SELECT exercicio, count(DISTINCT codigo_ibge) FROM clean.siconfi_receita WHERE tipo_receita='fundeb' GROUP BY 1"`
      dá ~138 em 2025, e o painel `/escola/financeiro?inep=51091194&ano=2025` diz "77,8% da receita do Fundeb do ano".
- [ ] A porta do painel da rede e o ano no endereço (#614/#615, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      `curl -s "$API/api/city/5103403/finance/anos"` lista os anos com folha; o perfil `/municipio/perfil?codigo_ibge=5103403` tem o cartão "Folha e Fundeb da rede municipal", e `/escola/financeiro?inep=51091194&ano=2025` abre em 2025.
- [ ] A folha por aluno, na rede e na escola (#618/#619/#622/#624/#625, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      o painel `/municipio/financeiro?codigo_ibge=5103403&ano=2025` tem "A folha por aluno nas escolas da rede" (com a lista) e a frase dos meses pela metade no bloco do Fundeb; `/escola/financeiro?inep=51171805&ano=2025` tem "A folha por aluno desta escola e a da rede" (se a folha e o Censo do LXC forem os mesmos do local).
- [ ] O custo do reforço e a folha contra o IDEB (#627/#628, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      o painel `/municipio/financeiro?codigo_ibge=5103403&ano=2025` tem "Quanto custa levar as escolas à mediana da rede" e "A folha por aluno e o IDEB" (se a folha, o Censo e o IDEB do LXC forem os mesmos do local).
- [ ] O IDEB da escola e só a edição mais recente (#631, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      `/escola/financeiro?inep=51088541&ano=2025` diz "IDEB dos anos iniciais (2023): 5,0 nesta escola…" sem nenhum IDEB de 2005, e o gráfico da rede de Cuiabá tem 50 escolas nos anos iniciais (se o IDEB do LXC for o mesmo do local).
- [ ] O mercado em volta da escola (#429, sem change nova; **carga nova**): a carga dos setores do Censo 2022
      (`perl ingestion_runner.pl --job=SetoresCenso2022`, ~1,5 GB do IBGE; precisa do `unzip` da #587 na imagem do minion,
      `deploy_minion_dev`), depois `deploy_backend_dev` e `deploy_frontend_dev`:
      `psql edumaps_dev -Atc "SELECT count(*) FROM clean.censo2022_setor"` ≈ 468 mil e
      `/escola/mercado?inep=35004681&raio=1000` diz "779 delas com 0 a 4 anos".
- [ ] Os concorrentes certos e comparáveis (#636/#637, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, depois do item da #429):
      `/escola/mercado?inep=35004897&raio=2000` põe o EMILIO RIBAS DE ENSINO FUNDAMENTAL COLEGIO em "Da mesma mantenedora" e a vista "Índices do EduMaps" mostra "Esta escola" no topo.
- [ ] Vale abrir aqui? O mercado de um ponto (#634, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, depois da carga dos setores da #429):
      `curl -s "$API/api/mercado?lat=-22.925&lon=-45.46&raio=1000" | jq .municipio.nome` dá "Pindamonhangaba", e `/mercado` mostra os setores ao escolher o município.
- [ ] O mapa da cidade com a oferta (#641, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da #429 e da #634):
      `curl -s "$API/api/mercado/escolas?bbox=-45.50,-22.96,-45.40,-22.88&camada=idade_0_4" | jq '.escolas|length'` ≈ 34.
- [ ] A lista das creches conveniadas (#643, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`):
      `curl -s "$API/api/network/5103403/conveniadas" | jq '.escolas|length'` dá 17, e `/municipio/compare?codigo_ibge=5103403` tem "Ver as 17 escolas conveniadas".
- [ ] As crianças longe da oferta e o link da cidade (#645/#646, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens do mercado):
      `curl -s "$API/api/mercado/longe/3538006?camada=idade_0_4" | jq .longe_1km` ≈ 3239, e `/mercado?ibge=3538006&camada=idade_0_4` abre Pindamonhangaba com os setores tracejados.
- [ ] Folha do SIOPE de 2025 de oito municípios de MT (carga, não código; para a comparação da #648): no minion do LXC,
      `query_siope` com `["510760",2025]`, `["510840",2025]`, `["510795",2025]`, `["510650",2025]`, `["510790",2025]`, `["510250",2025]`, `["510792",2025]` e `["510180",2025]`;
      `psql edumaps_dev -Atc "SELECT count(DISTINCT cod_municipio) FROM clean.remuneracao_municipal WHERE ano = 2025 AND cod_municipio::text LIKE '51%'"` dá 9.
- [ ] Folha do SIOPE de 2025 do resto de MT (carga, não código; 133 municípios, para a matriz de risco da P5): no minion do LXC,
      `query_siope` com `[<cod6>, 2025]` para cada rede de `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq -r '.sem_folha[].codigo_ibge[:6]'`;
      depois o mesmo `curl … | jq .cobertura.com_folha` dá 141 (Boa Esperança do Norte, `510183`, não tem planilha no SIOPE).
- [ ] Comparar as redes municipais da UF (#648, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, depois da carga da folha de MT):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq .cobertura.com_folha` dá 9, e `/municipio/comparar-redes?uf=MT&ano=2025` mostra Cuiabá com R$ 8.239 por aluno.
- [ ] A declaração parcial provável (#650, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, depois da carga do resto de MT):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '[.redes[]|select(.declaracao_parcial)|.municipio]'` dá Jangada e Rosário Oeste, e `/municipio/financeiro?codigo_ibge=5107701&ano=2025` tem o aviso no topo.
- [ ] O padrão e a posição de cada rede (#651, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '.redes[]|select(.municipio=="Poconé")|.vs_mediana_porte'` dá -2.3, e `/municipio/comparar-redes?uf=MT&ano=2025&destaque=5106505` abre com Poconé marcada.
- [ ] A proporção abaixo do piso (#655, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '.redes[]|select(.municipio=="Luciara")|[.abaixo_piso,.piso_base,.abaixo_piso_pct]'` dá [20,20,100].
- [ ] Quem gasta mais e entrega menos (#654, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '[.redes[]|select(.gasta_mais_entrega_menos.anos_iniciais)|.municipio]'` dá as 4 redes (Santa Cruz do Xingu, Santa Terezinha, General Carneiro, São José do Xingu).
- [ ] A seleção na folha estimada (#658, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '.redes[]|select(.municipio=="Poconé")|[.folha_por_aluno,.folha_por_aluno_declarada]'` dá [9058,7661].
- [ ] A folha por aluno da rede no painel (#659, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/city/5107776/finance?ano=2025" | jq '.folha_por_aluno_rede|[.folha_por_aluno,.folha_por_aluno_declarada]'` dá [11560,10890], o mesmo da comparação.
- [ ] O Fundeb estimado acima de 100% (#664, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '.redes[]|select(.fundeb_nota=="estimativa_acima_100")|.municipio'` dá as 4 redes (Porto dos Gaúchos, Ribeirão Cascalheira, Porto Alegre do Norte, Gaúcha do Norte).
- [ ] A dependência e o grau da estimativa (#663, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '[([.redes[]|select(.estimativa_fragil)]|length), [.redes[]|select(.gasta_mais_entrega_menos.anos_iniciais and (.gasta_mais_entrega_menos_declarada.anos_iniciais|not))|.municipio]]'` dá 24 e ["Porto Alegre do Norte","Poconé"].
- [ ] A estimativa frágil pelo peso (#667, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq '[.criterio_gasta.fragil_min_peso, ([.redes[]|select(.estimativa_fragil)]|length), (.redes[]|select(.municipio=="Poconé")|.peso_estimativa)]'` dá [10,10,18.2].
- [ ] As redes que a estimativa tira do quadro (#668, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, o quadro lista à parte São José do Xingu (anos iniciais, cortes R$ 9.406 e R$ 9.714) e Jaciara (anos finais).
- [ ] Os cortes de cada porte (#671, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, a tabela "Os cortes de cada porte" mostra 5 a 10 mil com R$ 9.713,50 · R$ 9.406 e IDEB 5,2, e "Mais de 500 mil" como não avaliado.
- [ ] O alcance da seleção (#672, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, anos finais, o quadro diz "Avaliadas nos anos finais: 45 de 141 redes com folha" e "porte com menos de 5 redes: 14 redes (55% das matrículas)".
- [ ] As escolas municipais sem folha (#675, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/city/5106505/finance?ano=2025" | jq -c '.escolas_sem_folha|[.escolas,.com_folha,.pct]'` dá [15,6,52.4]; na comparação de MT, 14 redes com `escolas_sem_folha.aviso`.
- [ ] O INSE das redes na comparação (#677, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq -c '[.criterio_inse, (.redes[]|select(.municipio=="Poconé")|.inse)]'` dá p25 4.88, med 5.01 e Poconé 4.82 (6 de 15, baixo).
- [ ] A seleção contra redes de INSE parecido (#679, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, Porto Alegre do Norte com "não entre as de INSE parecido" e a lista "Entrariam só na comparação com INSE parecido" com Diamantino, Juscimeira, São José do Xingu e Nova Mutum.
- [ ] O resultado e o núcleo antes do método (#681, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, o quadro começa por "5 redes marcadas entre as 130 avaliadas nos anos iniciais; 3 resistem…" e o método fica em "Como a seleção foi feita".
- [ ] De quantas escolas vem o IDEB (#683, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, a frase "3 das 5 redes marcadas têm o IDEB dos anos iniciais de uma escola só" e, na tabela, "5,1 · 1 esc." em Santa Cruz do Xingu.
- [ ] A entrega menor nas edições do IDEB (#684, sem change nova: `deploy_backend_dev` e `deploy_frontend_dev`, com os itens da comparação):
      `curl -s "$API/api/redes/comparar?uf=MT&ano=2025" | jq -c '[.criterio_persistencia.edicoes.anos_iniciais, [.redes[]|select(.gasta_mais_entrega_menos.anos_iniciais)|{(.municipio): .entrega_persistente.anos_iniciais}]]'` dá [2017,2019,2021] e true para Santa Terezinha, Porto Alegre do Norte e Poconé.
- [ ] As leituras lado a lado (#687, só frontend: `deploy_frontend_dev`, com os itens da comparação):
      em `/municipio/comparar-redes?uf=MT&ano=2025`, a tabela "As leituras de cada rede marcada" com Santa Terezinha e Poconé em 3 de 4 e o resumo "nenhuma às quatro".
- [ ] A escola no setor censitário (#690, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`; depois a task `refresh_escola_territorio`):
      `psql edumaps_dev -Atc "SELECT coalesce(motivo_sem_setor,'com_setor'), count(*) FROM analytics.escola_territorio GROUP BY 1"` dá ~145 mil com setor (local: 145.208 / 34.806 sem coordenada / 526 fora do município).
- [ ] O que pesa no IDEB da rede (#691, sem change nova: `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_dev`; depende da #690 materializada):
      `curl -s "$API/api/redes/3549904/contexto-ideb?etapa=anos_finais" | jq -c '[.n_escolas, (.fatores[]|select(.id=="renda_media")|.tipo)]'` dá [45,"positiva"].
- [ ] A página do contexto do IDEB (#692, só frontend: `deploy_frontend_dev`, depois da #690 e da #691):
      em `/municipio/contexto-ideb?codigo_ibge=3549904&etapa=anos_finais`, a frase "acompanha o território e o perfil dos alunos…", os gráficos por grupo e, no perfil da rede de São José dos Campos, o cartão "O que pesa no IDEB desta rede".
- [ ] O mapa da rede no território (#693, sem change nova: `deploy_backend_dev`, `deploy_frontend_dev`):
      `curl -s "$API/api/redes/3549904/territorio" | jq -c '[.recorte, .resumo]'` dá ["municipio", {abaixo 31, media_ou_acima 35, ...}] e a seção "O mapa da rede" desenha os setores.
- [ ] As escolas nas pontas da rede (#694, sem change nova: `deploy_backend_dev`, `deploy_frontend_dev`):
      `curl -s "$API/api/redes/3549904/contexto-ideb?etapa=anos_finais" | jq -c '.extremos.comparacao[]|select(.id=="renda_media")|.valor'` dá 2.49.
- [ ] A rede entre as redes da UF (#695, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`; depois a task `refresh_contexto_ideb_redes` sem argumento, para o país, com a #690 materializada):
      `curl -s "$API/api/redes/3549904/contexto-ideb/entre-redes" | jq -c '[.calculado, .n_redes]'` dá [true, ~79].
- [ ] A base e a metodologia do contexto do IDEB (#696, sem change nova: `deploy_backend_dev`, `deploy_frontend_dev`, `deploy_analytics_dev`):
      `curl -s "$API/api/fontes" | jq -c '.[]|select(.id=="contexto_ideb_edumaps")|.versao'` dá "contexto-v2"; o bloco "Contexto do IDEB" aparece em `/base-analise`.
- [ ] O contexto do IDEB além do INSE (#707, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_dev`; depois `refresh_contexto_ideb_redes` para o país de novo, versão `contexto-v3`):
      `curl -s "$API/api/redes/3554102/contexto-ideb" | jq -c '.fatores[]|select(.id=="renda_media")|.parcial'` dá rho ≈ −0,01, tipo "some".
- [ ] O aviso sobre a cor (#706, sem change nova: `deploy_backend_dev`, `deploy_frontend_dev`):
      `curl -s "$API/api/redes/3554102/contexto-ideb" | jq -r .aviso_cor` começa por "A cor mede a desigualdade".
- [ ] No limite (#708, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_dev`; depois `refresh_contexto_ideb_redes` para o país):
      `curl -s "$API/api/redes/3554102/contexto-ideb" | jq -c '.fatores[]|select(.id=="pct_analfabeto_15mais")|.no_limite'` dá true.
- [ ] PDDE por UEx (#713, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`; depois a carga `CGU` de 2023 a 2025, um ano por vez):
      `psql edumaps_dev -Atc "SELECT origem_municipio, count(*) FROM clean.pdde_uex GROUP BY 1"` lista siafi, cnpj e nao_resolvido.
- [ ] A UEx ligada à escola (#714, change nova: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`; depois da carga CGU, `ligar_uex_escola` para o país):
      `psql edumaps_dev -Atc "SELECT confianca, count(*) FROM clean.uex_escola_sugestao GROUP BY 1"` lista alta, media, baixa e sem_candidato.
- [ ] O dinheiro da escola (#715 e #716, change nova `pdde_calendario`: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`; o `ligar_uex_escola` do país refaz o calendário):
      `psql edumaps_dev -Atc "SELECT ano, mes_mediano, mes_p75 FROM analytics.pdde_calendario ORDER BY 1"` traz 2023 a 2025; a página `/gestor/dinheiro` abre com login de gestor; `/api/rede/pdde/saldo-parado` responde 200 com a conta de rede.
- [ ] O PDDE Info e a ligação pelo FNDE (#729, change nova `pdde_fnde`: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`; copiar `raw/pddeinfo/` para o host e rodar o job `PDDEInfo` com `--arg dir=...` por ano; depois `ligar_uex_escola` do país):
      `psql edumaps_dev -Atc "SELECT origem, count(DISTINCT codigo_inep) FROM analytics.pdde_escola_mes GROUP BY 1"` lista fnde, automatica e gestor.
- [ ] A prestação de contas do PDDE (#717, change nova `pdde_prestacao_contas`: `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`; recarregar o `PDDEInfo` dos anos já carregados para preencher `pc_texto`):
      a página `/gestor/dinheiro` mostra a seção "Prestação de contas do PDDE"; `/api/rede/pdde/prazos?ano=2025` responde 200 com a conta de rede.
- [ ] O plano de manutenção (#718, change nova `manutencao_escola`) e o menu do painel do gestor (PR #733): `deploy_db_dev`, `deploy_backend_dev`, `deploy_frontend_dev`:
      `/gestor/manutencao` abre com login de gestor; o painel do gestor mostra os grupos Comunidade, Gestão, Dinheiro da escola e Documentos.
- [ ] A barra do topo no celular (#734, PR #735): `deploy_frontend_dev`. Num celular (ou janela < 1024 px), o topo mostra **☰ Menu** e a página não rola na horizontal.
- [ ] O dinheiro da rede (#719, change nova `pdde_fnde_indice_inep`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`. Com a conta de rede, `/rede/dinheiro` abre em poucos segundos (as UEx não ligadas não podem passar de ~2 s).
- [ ] A execução da educação por subfunção (#720, change nova `siconfi_execucao_educacao`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`. Depois, a carga do país (horas; 1 req/s), ano a ano: `carton exec perl ingestion_runner.pl --job SICONFI --arg execucao=1 --arg todos=1 --arg exercicio=AAAA` para 2025, 2024, 2023 e 2026. Conferir: `psql edumaps_dev -Atc "SELECT exercicio, count(DISTINCT ente) FROM clean.siconfi_execucao_educacao GROUP BY 1"` (~5.590 entes por exercício fechado) e `/rede/dinheiro` com a seção da execução.
- [ ] O dinheiro da educação no município (#722, sem change nova): `deploy_backend_dev`, `deploy_frontend_dev`. Abrir `/municipio/dinheiro?codigo_ibge=3554102` sem login: as cinco seções com fonte e data; um município sem dado abre com a mesma estrutura. Conferir que "Baixar CSV" salva o arquivo (aqui, na rede e na prestação de contas).
- [ ] Os mínimos legais da educação (#721, change nova `siconfi_minimos_educacao`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`. A carga da execução (#720) já traz o Anexo 14; se ela tiver rodado antes deste deploy, completar com `carton exec perl ingestion_runner.pl --job SICONFI --arg minimos=1 --arg todos=1 --arg exercicio=AAAA` por ano. Conferir: `psql edumaps_dev -Atc "SELECT exercicio, count(DISTINCT ente) FILTER (WHERE pct_aplicado IS NOT NULL) FROM clean.siconfi_minimos_educacao WHERE indicador = 'mde' GROUP BY 1"` e a seção 4 de `/municipio/dinheiro?codigo_ibge=3554102`.
- [ ] O repasse federal por aluno e a Amazônia Legal (#723, change nova `amazonia_legal`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `psql edumaps_dev -Atc "SELECT sigla_uf, count(*) FROM clean.amazonia_legal GROUP BY 1"` (MA = 181; 773 no total) e `/municipio/comparar-redes?uf=MA` com a seção do repasse e o filtro da Amazônia Legal.
- [ ] Os achados da rodada do dinheiro (#750–#756; change nova `cgu_acao_nome`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_analytics_worker_dev`, `deploy_frontend_dev`. Conferir: em `/municipio/dinheiro?codigo_ibge=3554102`, os programas com nome, o PNAE 2024 "⚠️ sem registro", o MDE "na margem"; `/municipio/comparar-redes?uf=MA` com o quadro dentro × fora da Amazônia Legal. A próxima carga da CGU grava `clean.cgu_acao_nome` (o nome da ação 00VI). A ligação UEx → escola de uma UF agora leva minutos (SP: ~10 min).
- [ ] Os anos padrão, "Registrar ação PDDE" e a ação paga que não atrasa (#758–#760, PRs #764–#766, sem change nova): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/gestor/dinheiro` abre no último ano com repasse; `/rede/dinheiro` mostra o "Exercício no FNDE"; o convite "Registrar ação PDDE" abre o plano com o formulário; uma ação paga até o prazo não aparece como atrasada.
- [ ] O saldo não acompanhado, a pendência UEx × EEx e o dinheiro no documento da rede (#761–#763, PRs #767–#769, sem change nova): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir, com a conta de rede: em `/rede/dinheiro`, a coluna "Saldo estimado" mostra "não acompanhado" nas escolas sem ação PDDE no plano; a "Situação das escolas no FNDE" separa UEx e EEx, com o alerta da EEx quando houver; e `/rede/documento` traz "O dinheiro da educação".
- [ ] As fontes do dinheiro, os mínimos e as lacunas na comparação e a evolução das matrículas (#770–#773, PRs #774–#777; change nova `censo_matriculas_serie`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_frontend_dev`. Depois, carregar as edições anteriores do Censo com os CSVs do INEP (`microdados_ed_basica_AAAA.csv`, baixados à mão, porque o servidor não envia o certificado intermediário): `carton exec perl ingestion_runner.pl --job CensoMatriculasSerie --arg ano=2024 --arg csv=...` e o mesmo para 2023. Conferir: `/fontes` com os cartões do dinheiro; `/municipio/comparar-redes?uf=SP` com "Os mínimos legais da educação" e "Programas sem registro num ano"; e a vista "Evolução das matrículas" em `/escola/mercado?inep=35005466`.
- [ ] Os mínimos fora do plausível, a pendência no FNDE pública e a evolução das matrículas (#778–#780, PRs #783–#785, sem change nova; depende da change `censo_matriculas_serie` e da carga do Censo do item anterior): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/dinheiro?codigo_ibge=3503406` (Arealva) com "Fora do plausível" no Fundeb; `/municipio/dinheiro?codigo_ibge=1200435` com as 47 escolas com pendência da prefeitura; `/escola/panel?inep=35211576` com "As matrículas da escola"; o cartão "As matrículas da rede" em `/rede`.
- [ ] O total do mercado privado do raio e o dinheiro dos municípios na base de análise (#781–#782, PRs #786–#787, sem change nova; depende da carga da série do Censo, item #773): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/escola/mercado?inep=35005466&raio=1000`, vista "Evolução das matrículas", com "O mercado privado do raio cresceu 5,5%" e a linha "Total dos concorrentes"; `curl '/api/base-analise/dinheiro-municipios.csv?uf=SP&exercicio=2025'` com 645 linhas (22 abaixo, 49 na margem, 2 fora do plausível); o bloco "Baixar o dinheiro da educação dos municípios" em `/base-analise?uf=SP`.
- [ ] O PDDE devido e o pago pelo dono da pendência (#788, PR #792, sem change nova; depende da carga do PDDE Info): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/dinheiro?codigo_ibge=1200435`, com o alerta "47 escola(s) com pendência da prefeitura: R$ 247.072,00 devidos em 2025, nada pago" e a tabela por dono; o cartão `pdde-retido-v1` em `/fontes`.
- [ ] As outras redes do município nas matrículas (#789, PR #793, **change nova** `censo_matriculas_serie_rede` + recarga): `deploy_db_dev` (a change preenche 2025 a partir de `clean.censo_escolas`); depois recarregar 2023 e 2024 com `CensoMatriculasSerie` (`--arg ano=2023 --arg csv=raw/censo_escolar/2023/microdados_ed_basica_2023.csv`, idem 2024; a carga agora grava `tp_dependencia` e `co_municipio`); depois `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `psql edumaps_dev -Atc "SELECT nu_ano_censo, count(*) - count(tp_dependencia) FROM clean.censo_matriculas_serie GROUP BY 1"` (0 em cada edição); o painel da rede de Taubaté com "As outras redes do município" (municipal −4,4%, estadual −14,6%, privadas +0,5%, município −5%); o painel público de 35211576 com a coluna "Rede municipal de Taubaté". Antes da recarga, a tela diz "ainda não está carregada".
- [ ] As matrículas das redes na comparação (#790, PR #794, sem change nova; **depende da recarga do #789**): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/comparar-redes?uf=SP`, bloco "As matrículas das redes" com "469 de 645 redes municipais perderam alunos de 2023 a 2025 e 175 ganharam; a soma das redes -2,4%" e Ilha Solteira (-14,5%) no topo com o filtro de 1.000 alunos; a coluna "Variação das matrículas" na tabela das redes com folha.
- [ ] As públicas do raio no mercado (#791, PR #795, sem change nova): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/escola/mercado?inep=35005466&raio=2000`, vista "Evolução das matrículas", com "No mesmo período, as públicas do raio perderam 331 alunos (−7,4%) e o mercado privado ganhou 820 alunos (+5%)", as linhas "Públicas do raio", "Rede municipal" e "Rede estadual" no rodapé e o aviso.
- [ ] A série do mercado do raio por etapa (#800, PR #802, sem change nova; usa as etapas de `censo_matriculas_serie`, já carregadas): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/escola/mercado?inep=35005466&raio=2000`, vista "Evolução das matrículas", o quadro "Em que etapa o raio cresce" com "mas a pré-escola privada encolheu 13,8% (156 alunos)", e o seletor na pré-escola com "Na pré-escola, o mercado privado do raio encolheu 13,8%".
- [ ] As matrículas das redes por etapa na comparação (#799, PR #803, sem change nova; usa as etapas de `censo_matriculas_serie`): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/comparar-redes?uf=SP`, bloco "As matrículas das redes", com "A soma das redes caiu 2,4% de 2023 a 2025, mas os anos iniciais cresceram 1,4%…" e, na etapa Pré-escola, "430 de 645 redes municipais perderam alunos na pré-escola".
- [ ] As escolas públicas vizinhas na mesma etapa (#798, PR #804, sem change nova; usa `censo_matriculas_serie` e a geometria de `censo_escolas`): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/escola/panel?inep=35211576`, bloco "As escolas públicas vizinhas", a 1 km, na pré-escola: "a escola perdeu 34 aluno(s) (-25,6%)… as que ganharam somam +40 (3 escolas) e as que perderam somam −33 (1 escola)".
- [ ] As prefeituras com o PDDE retido (#797, PR #805, sem change nova; usa `pdde_fnde_repasse` e `censo_escolas`): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/comparar-redes?uf=AM`, bloco "PDDE retido pela pendência da prefeitura": "Em AM, 3 prefeituras têm 207 escolas municipais… R$ 1.233.411 devidos e nada pago" e "No país: 73 prefeituras, 646 escolas e R$ 5.108.232 sem pagar" (os números dependem da carga do PDDE Info no LXC).
- [ ] As crianças da idade nas matrículas (#801, PR #806, **change nova** `sinasc_nascidos` + carga): `deploy_db_dev`; `deploy_analytics_dev` (instala o `read.dbc` do GitHub no commit fixado `52e0b15e`, ver `$readdbc_ref`; o plumber ganha `/sinasc/contagens`); `deploy_backend_dev` e `deploy_minion_dev` (job `SinascNascidos`, watchdog com o SINASC); `deploy_frontend_dev`. Depois, no backend, `carton exec perl -Ilib ingestion_runner.pl --job=SinascNascidos` (243 arquivos do FTP do DATASUS, ~3h30; se cair, repetir com `--arg retomar=1`). Conferir: `psql edumaps_dev -Atc "SELECT substring(arquivo from 5 for 4), count(DISTINCT arquivo) FROM clean.sinasc_nascidos GROUP BY 1 ORDER BY 1"` (27 em cada ano de 2017 a 2025); no painel da rede de Taubaté, "As outras redes do município" em Pré-escola com "7.939 na edição de 2023 e 7.295 na de 2025 (-8,1%)" e, em Creche, a marca de dado preliminar.
- [ ] As crianças dos próximos anos (#807, PR #811, sem change; depende da carga do SINASC do #801): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: no painel da rede de Taubaté, Pré-escola, "de 2029 já nasceram: 6.436 em Taubaté, -11,8% sobre as 7.295 da edição de 2025" e a série até 2029; em Creche, "ainda está nascendo"; no mercado de 35005466 a 2 km, o bloco "A geração da pré-escola na cidade" (São José dos Campos, 17.531 → 15.198, -13,3%).
- [ ] A geração ao lado das redes na comparação (#808, PR #812, sem change; depende da carga do SINASC do #801): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: em `/municipio/comparar-redes?uf=SP`, nas matrículas, Pré-escola: "as redes municipais de SP perdem 7,9%, e as crianças da idade caíram 8,1%. 45 das 398 redes com 1.000 alunos ou mais perdem mais de 5 pontos além da geração"; o filtro "Perderam mais de 5 pontos além da geração" com 45 redes (São Sebastião da Grama −36,9 p.p.).
- [ ] As crianças da idade no painel público da escola (#809, PR #813, sem change; depende da carga do SINASC do #801): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: no painel de 35211576 (EMEI Albertina), a coluna "Crianças da idade em Taubaté" (creche −6,1%, pré −8,1%) e a frase "Na pré-escola: a escola -25,6%; a rede municipal de Taubaté -5,7%; as crianças da idade em Taubaté -8,1%; as de 2029 já nasceram: -11,8% sobre 2025".
- [ ] O PDDE retido por exercício (#810, PR #814, sem change; `pdde-retido-v2`): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: em `/municipio/comparar-redes?uf=AM`, no PDDE retido, o seletor de exercício; em 2025, a frase "1 prefeitura com pendência da prefeitura em 2024 em AM não tem pendência em 2025; nas escolas dela, R$ 2.694.249 de 2024 seguem sem pagamento… No país, 59 prefeituras, com R$ 7.595.029 de 2024 sem pagamento"; em 2024, Lábrea (134 escolas). Em `/municipio/dinheiro?codigo_ibge=1302405&exercicio_pdde=2024`, o bloco do FNDE em 2024. O cartão `pdde-retido-v2` em `/fontes`. A primeira carga do bloco leva de 5 a 10 s (cache de 10 min).
- [ ] O provedor de LLM no modo auto (#815, PR #816, sem change): `deploy_analytics_dev` (o `httr2` já vem com o `ellmer`) e `deploy_backend_dev` (a opção `auto` no Painel). **Sem mudança de comportamento no LXC:** o Rexfile segue gravando `EDUMAPS_LLM_PROVIDER=gemini` no `.Renviron`. Conferir: `grep "LLM:" ` no log do Plumber depois de uma pergunta ao Assistente (`motivo=ambiente: gemini`). Para usar um Ollama na rede: `EDUMAPS_LLM_PROVIDER=auto`, `OLLAMA_HOST=…`, `OLLAMA_MODEL=qwen3.5:9b` e a chave do Gemini em `EDUMAPS_LLM_REMOTE_API_KEY` (ver `docs/admin/llm-provedor.md`).
- [ ] O Assistente com a série das matrículas e os nascidos (#818, PR #821, **change nova** `analytics_mv_criancas_idade`; depende da carga do SINASC do #801): `deploy_db_dev` (cria a MV, o GRANT ao `edumaps_leitor` e a `analytics.refresh_views_ingestao()` com a MV); `deploy_analytics_dev` (o dicionário do Assistente e a conferência); `deploy_backend_dev`, `deploy_minion_dev`, `deploy_frontend_dev`. **Se a carga do SINASC já rodou antes da change, refrescar a MV uma vez:** `psql edumaps_dev -c "REFRESH MATERIALIZED VIEW analytics.mv_criancas_idade"`. Conferir: `SELECT edicao, total FROM analytics.mv_criancas_idade WHERE codigo_ibge = 3554102 AND etapa = 'pre_escola' AND completo ORDER BY 1` (2025: 7.295; 2029: 6.436); no Assistente, "Respondido por …" e a nota do painel; a conferência com `Rscript /pkg/inst/scripts/conferencia-assistente.R` (ver `docs/admin/llm-provedor.md`).
- [ ] As tabelas no markdown do Assistente (PR #820, sem change): `deploy_frontend_dev`. Conferir: uma resposta com tabela vira `<table>`.
- [ ] O provedor do LLM editável no Painel e o modelo/URL do provedor novo (PR #822, sem change): `deploy_backend_dev` e `deploy_analytics_dev`. Conferir: Integrações › Assistente do Censo › Provedor editável; com `gemini` no Painel e sem modelo, o log do Plumber diz `provedor=gemini modelo=gemini-flash-lite-latest motivo=painel: gemini`.
- [ ] A geração até 2029 na comparação (#819, PR #823, sem change; depende do #818): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/municipio/comparar-redes?uf=SP`, Pré-escola: a coluna "Crianças até 2029" e "Até 2029, as crianças da idade da pré-escola em SP caem 14,1% (já nasceram). 130 das 398 redes…"; o #808 inalterado (45 de 398).
- [ ] O mapa da UF (#825, PR #828, **change nova** `analytics_mv_malha_uf`): `deploy_db_dev` (cria a MV com a malha simplificada e as regiões; cerca de 13 s para o país); `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `SELECT count(*) FROM analytics.mv_malha_uf WHERE sigla_uf = 'SP'` (645); `/uf/mapa?uf=SP&indicador=ideb&etapa=anos_iniciais`: "A classe crítica (1º quintil (até 6,0)) se concentra na região de São Paulo: 24 dos 50 municípios da região (48%), contra 23,1% na UF (2,1 vezes)"; a malha `/api/redes/mapa-uf/malha?uf=SP` com cerca de 570 kB (125 kB com gzip); o cartão `mapa-uf-v1` em `/fontes`.
- [ ] A página de Análises com cards por tema (#829, PR #830, sem change): `deploy_frontend_dev`. Conferir: o menu "Análises" abre `/analises`, com os três temas e um desenho por card; dentro de `/uf/mapa` e de `/cluster/geotag`, o menu segue marcado.
- [ ] A rede estadual no mapa da UF (#826, PR #831, sem change; `mapa-uf-v2`; depende do #828): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/uf/mapa?uf=SP&rede=estadual&indicador=ideb&etapa=medio`: "A classe crítica (1º quintil (até 4,1)) se concentra na região de Bauru: 14 dos 37 municípios da região (37,8%), contra 22,1% na UF (1,7 vezes)"; com `indicador=pdde_retido`, a API responde 400 `indicador_fora_da_rede`; o cartão `mapa-uf-v2` em `/fontes`.
- [ ] O gráfico de dispersão no Assistente do Censo (#832, PR #833, sem change): `deploy_analytics_dev` (o tipo `dispersao` na ferramenta e no prompt) e `deploy_frontend_dev` (o ScatterChart). Conferir: no Assistente, "Faça um gráfico de dispersão do IDEB dos anos iniciais contra o INSE das escolas municipais de <município>" → os pontos com o nome no tooltip, a linha do r de Pearson ("mostra associação, não causa") e a tabela com o ponto, o x e o y.
- [ ] O contexto do IDEB da rede estadual (#826, PR #834, sem change; `contexto-v4`; depende do #831): `deploy_backend_dev`, `deploy_frontend_dev`. **Não é preciso recalcular `analytics.contexto_ideb_redes`:** as linhas seguem `contexto-v3` (`$VERSAO_REDES`). Conferir: `/municipio/contexto-ideb?codigo_ibge=3549904&rede=estadual&etapa=medio`: "43 escolas estaduais com IDEB nesta etapa", a distorção idade-série com ρ −0,65 e "continua" com o INSE; no mapa, 21 na média ou acima, 22 abaixo e 21 sem IDEB; a seção "A rede entre as redes" leva ao mapa da UF. Sem `rede`, São José dos Campos nos anos finais segue com a renda +0,63. `/fontes`: `contexto-v4`.
- [ ] As divisões do município no mapa da rede (#827, change nova `clean_setor_divisao`): `deploy_db_dev`, `deploy_backend_dev`, `deploy_minion_dev`, `deploy_frontend_dev`. Depois, a carga das divisões (só os atributos do GPKG, cerca de 3 min, mais o download de 1,5 GB se o bruto não estiver no host): `carton exec perl ingestion_runner.pl --job SetoresCenso2022 --arg so=divisao` (ou com `--arg gpkg=<caminho do BR_setores_CD2022.gpkg>`). Ela refresca `analytics.mv_divisao_municipio`. Conferir: `psql edumaps_dev -Atc "SELECT nivel, count(*) FROM analytics.mv_divisao_municipio GROUP BY 1"` (bairro 17.543, distrito 7.351, subdistrito 803) e `/municipio/contexto-ideb?codigo_ibge=3550308`: "Distritos (96; 15 com cor)", com Cidade Tiradentes em primeiro na tabela (17 de 19).
- [ ] O IDEB contra o esperado pelo INSE no mapa da UF (#825 PR 2, sem change; `mapa-uf-v3`, `ideb-inse-uf-v1`): `deploy_backend_dev`, `deploy_frontend_dev`. Conferir: `/uf/mapa?uf=SP&indicador=ideb_inse&etapa=anos_iniciais`: "A reta das 334 redes da UF … R² 0,18", Campinas com −0,85; `/fontes` com o cartão "O IDEB contra o esperado pelo INSE".
- [ ] O acervo das normas do PDDE (#838): `deploy_db_dev` (change `clean_normas_pdde`), `deploy_backend_dev` e `deploy_minion_dev` (o `poppler-utils` do pdftotext). Carga: `perl ingestion_runner.pl --job=NormasPdde` (9 PDFs do gov.br, cerca de 4 MB). Conferir: 8 normas e 548 trechos; a 22/2023 recusada (texto embaralhado); `/fontes` com "As normas do PDDE".
- [ ] A busca nas normas do PDDE (#839, PR 1): `deploy_db_dev` (change `clean_normas_trecho_busca`), `deploy_backend_dev`, `deploy_minion_dev` e `deploy_analytics_dev` (a rota `normas/embed`). O LXC `analytic` precisa de um Ollama com o `bge-m3` (`ollama pull bge-m3`, cerca de 1,2 GB) ou do remoto (`EDUMAPS_EMBED_REMOTE_*`). Depois do `NormasPdde`: `perl ingestion_runner.pl --job=NormasPddeEmbed`. Conferir: `SELECT embedding_modelo, count(*) FROM clean.norma_trecho GROUP BY 1` dá `bge-m3 | 548`, e 17 trechos com `vedacao`.
- [ ] O método `diretrizes-v2` (#840): `deploy_db_dev` (change `clean_normas_trecho_base`), `deploy_backend_dev` e `deploy_analytics_dev`; depois a carga `--job=NormasPdde` (o manifesto `normas-pdde-v2` marca a base; o vetor dos trechos iguais fica). Conferir: `SELECT count(*) FROM clean.norma_trecho WHERE base` = 20, e `perl -Ilib script/diretrizes/avaliar.pl --so V19` responde "há vedação" (`checagem_de_vedacao`).
- [ ] O que as normas do PDDE dizem sobre a ação (#839, PR 2): `deploy_backend_dev` e `deploy_analytics_dev` (a rota `normas/classificar`), sem change. A classificação só roda no Ollama local (o `qwen3.5:9b`) enquanto o Painel não ligar "Normas do PDDE: permitir o provedor remoto"; no LXC sem Ollama, ou se instala o Ollama com os dois modelos, ou se liga a chave no Painel (a descrição da ação vai ao remoto). Conferir: `perl -Ilib script/diretrizes/avaliar.pl --so V01,B01` responde "há vedação" e "há base"; `/fontes` com o cartão "O que as normas do PDDE dizem sobre a ação".
- [ ] Nomes da folha (#536): `psql edumaps_dev -Atc "SELECT ano, count(*) FILTER (WHERE nome_profissional LIKE '%?%') FROM clean.remuneracao_municipal WHERE cod_municipio = '510340' GROUP BY 1"`
      dá 93 em 2025 e 0 em 2026, se a folha do LXC for a mesma do local (senão, conferir só que o verify passa).
- [ ] O backend alcança o motor pelo `analytics_url` do LXC
      (`http://analytic:8000`, em `files/edumaps_db.conf`):
      `ssh root@backend.edumaps 'curl -s -o /dev/null -w "%{http_code}\n" http://analytic:8000/health'`
      → 200. O `run.R` escuta em `0.0.0.0`.

## 6. Cargas pós-deploy

Rodar no `backend.edumaps`, em `/opt/edumaps/backend`, uma de cada vez
(conferir o minion entre elas):

1. **INEP — rendimento e distorção (#376):**
   ```bash
   perl -Ilib ingestion_runner.pl --job=INEPIndicadores
   ```
   Esperado: ~925 mil (rendimento) e ~933 mil (distorção) linhas para
   2023–2025, como na carga local. O LXC precisa alcançar
   `download.inep.gov.br`; a cadeia TLS vai versionada em
   `lib/EduMaps/Ingestion/certs/`.
2. **ANTT (#168):** antes, ver a memória livre do minion
   (`free -h`): a carga completa teve pico de 1,67 GB local.
   ```bash
   perl -Ilib ingestion_runner.pl --job=ANTT
   ```
   Esperado: ~80% dos acidentes com município. Se faltar memória, rodar com
   `--arg apenas_marcos` depois de uma carga parcial (nota técnica 189).
3. **Índices das escolas recalculados (#459, #467, #471, #473, #475 e #524)**, nesta ordem, depois do
   `deploy_db_dev` e do `deploy_backend_dev` (a MV já sai recalculada da change;
   o `ranking.pl` precisa ser o da #467, que remove quem saiu do ranking):
   ```bash
   perl -Ilib bin/ranking.pl                      # ranking pré-calculado, índices e IDEB (#506; ~1 min)
   ./script/edumaps.pl eval 'app->build_controller->refresh_school_embeddings'   # escolas semelhantes
   ```
   Esperado: média do `score_diversidade_discente` perto de 3,7 (era 6,0 antes da #459 e 4,4 na `indices-v3`);
   `score_capacidade_atendimento` das escolas públicas perto de 6,2 nos municípios com menos de 20 mil habitantes e de 5,6 nos com mais de 500 mil (#473);
   `score_capacidade_gestora` com média perto de 4,75 nas privadas e 5,47 nas públicas (#475);
   `score_capacitacao_docente` com média perto de 4,85 nas privadas (era 3,88, teto de 8) e 6,41 nas públicas, máximo 10 nas duas (#524);
   ~2.067 escolas com `score_capacitacao_docente` nulo e ~1.774 com a
   diversidade nula (Censo 2025); `analytics.ranking_escola` sem nenhuma linha
   de escola sem o índice (`capacitacao_docente`/`todas` com ~178,5 mil);
   `refresh_school_embeddings` termina com ~178 mil vetores. O IVET vem no
   §7 (precisa do `deploy_analytics_dev` do §5, com `ivet-v1.9`).

4. **População por idade do Censo 2022 (#533):** depois do `deploy_db_dev`
   (change `populacao_idade_censo2022`) e do `deploy_backend_dev`.
   ```bash
   perl -Ilib ingestion_runner.pl --job=IBGEPopulacaoIdade
   ```
   Esperado: 5 requisições ao `apisidra.ibge.gov.br`, 222.800 registros de
   5.570 municípios em ~30 s; `SELECT sum(populacao_total) FROM clean.populacao_idade`
   dá 203.080.756. O job aborta, sem gravar, se as faixas não somarem o total.

## 7. Isócrona ES/MG e IVET (#295)

Os CSVs ficam no host local (`~/Code/Data/osm/piloto_es_s2/` e
`~/Code/Data/osm/piloto_mg/`); os scripts falam com o banco por SSH. Da raiz do
repositório:

```bash
bash db/isocrona/cobertura_snapshot.sh            # deve acusar ES e MG fora do vigente
UF=ES CSV=~/Code/Data/osm/piloto_es_s2/isocrona_escolar.csv SNAPSHOT=<vigente> \
  bash db/isocrona/recarregar_csv.sh
UF=MG CSV=~/Code/Data/osm/piloto_mg/isocrona_escolar.csv SNAPSHOT=<vigente> \
  bash db/isocrona/recarregar_csv.sh
bash db/isocrona/cobertura_snapshot.sh            # rc=0: nenhuma UF fora
```

`<vigente>` é o snapshot mais recente que o primeiro `cobertura_snapshot.sh`
mostra (esperado `2026-10-21`). A carga roda destacada no host do banco
(systemd-run); acompanhar pela unit `carga-<UF>`.

Depois, reprocessar o IVET pelo job `refresh_ivet` (fila `analytics`), como na
validação de 2026-10-20, e conferir:

- [ ] ES e MG com acesso calculado (não `n/d`), fórmula `ivet-v1.9` (#459 e #471: insumo de diversidade corrigido; #467: índice vazio sem registro; #473: lotação por turno; #475: partes da capacidade gestora; #524: concursados vazios nas privadas).
- [ ] Publicáveis próximos dos 145 mil da última medição nacional.
- [ ] **Medir a régua da versão vigente (#489, RK-02).** As medições
      publicadas (§4.8 de `docs/analises/ivet.md`) são da `ivet-v1.2`, de antes
      da escala log do bloco C, e a ajuda do gestor deixou de citá-las:
      ```bash
      ssh root@analytic.edumaps 'cd /opt/edumaps/analysis/edumapsr && Rscript inst/scripts/medir-ivet-nacional.R'
      ```
      Registrar a distribuição (p25, p50, p75, p90, publicáveis) da `ivet-v1.9`
      no §4.8 e repor a régua na §4.1 da ajuda `docs/ajuda/gestor/ivet.md`
      (commit só de documentação).
- [ ] Fechar a #295 e abrir a issue de Sul, Centro-Oeste e Norte (~47 mil
      escolas), condicionada a ampliar o disco do banco.

## 8. Fechamento

- [ ] Imagens Docker locais já correspondem ao `main` (feito nos merges).
- [ ] `memory.md`: sessão do deploy, com o que rodou, contagens e o que ficou.
- [ ] Remover o "LXC fora" das pendências; a #138 segue para a medição dos
      componentes no LXC (spec `docs/specs/2026-11-13-similaridade-territorial.md`).
- [ ] `tools/notify/notify.sh --event done --title "Deploy do LXC" --msg "..."`.

## Se algo der errado

| Sintoma | Causa provável | O que fazer |
|---|---|---|
| `deploy_backend_dev` aborta com "EDUMAPS_CONFIG_MASTER_KEY vazia" | variável não exportada neste shell | passo 0 |
| `Cannot find change ... in sqitch.plan` | rsync incompleto (plano velho no host) | refazer `rex prepare` e conferir `wc -l` do plano no host |
| Minion `failed` logo após o deploy | módulo Perl novo ausente (ex.: `Crypt::Argon2`, `Crypt::URandom`) | `journalctl -u edumaps-minion -n 50`; o `deploy_backend_dev` instala o `cpanfile` (repetir backend e depois minion) |
| Login do gestor recusa senha certa | conta antiga ainda com hash velho | não deveria: o hash antigo é aceito e regravado no primeiro login certo (nota 165); olhar o log |
| `deploy_analytics_dev` falha na verificação | dependência do `DESCRIPTION` sem lib de sistema | a mensagem lista o pacote; instalar a lib `-dev` e repetir |
