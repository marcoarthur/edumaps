# Job de monitoramento do dados.gov.br (#885)

Todo dia às **03:00** (America/Sao_Paulo), o backend procura no Portal
Brasileiro de Dados Abertos os conjuntos **novos ou atualizados** desde a
última execução bem-sucedida, classifica cada um e grava um relatório. O job
avisa pelo Telegram quando encontra um candidato. Ele **não baixa nem carrega
dado nenhum**: lê só os metadados do catálogo. Incluir uma fonte no EduMaps
continua sendo uma decisão humana.

## A API (não é mais a CKAN)

A API CKAN que muitos exemplos ainda citam (`/api/3/action/package_search`)
devolve **401**: o portal migrou. A API em uso é a própria do portal, com o
OpenAPI público em `https://dados.gov.br/v3/api-docs`:

| Uso | Endpoint |
|---|---|
| lista (por termo ou organização, 20 por página) | `GET /dados/api/publico/conjuntos-dados?nomeConjuntoDados=…&idOrganizacao=…&pagina=N` |
| detalhe (descrição, tags, recursos, granularidade) | `GET /dados/api/publico/conjuntos-dados/{id}` |
| o id de uma organização | `GET /dados/api/publico/organizacao?nome=…` |

A lista **não filtra por data**. O job faz o filtro incremental: entra o
conjunto cuja `ultimaAlteracaoMetadados` ou `ultimaAtualizacaoDados` seja
posterior à última execução bem-sucedida. Na primeira execução, a janela é de
7 dias.

## Configurar

1. **Gerar a chave.** A chave é **pessoal**: entre em dados.gov.br com a conta
   gov.br, abra **Minha Conta** e gere a chave da API. Ninguém gera essa chave
   pelo developer.
2. **Gravar a chave** no Painel de Configuração → Integrações → Portal de Dados
   Abertos → **Chave da API** (`integrations.dados_gov.api_key`). A chave fica
   cifrada no banco, como as outras, e precisa da `EDUMAPS_CONFIG_MASTER_KEY`.
3. **Ligar o aviso** (opcional). O aviso sai pelo bot do Telegram, com a ação
   `admin_notification`. Para recebê-lo, a ação tem de estar entre as ações
   permitidas do bot (Painel de Configuração → Bot Telegram).
4. O job vem ligado. Para desligá-lo, use **Monitoramento ligado**
   (`integrations.dados_gov.enabled`); a mudança vale na próxima execução, sem
   reiniciar o worker.

Sem a chave, o job roda, registra `sem_chave` e o motivo, e **não avança** o
estado. Quando a chave entra, a execução seguinte começa da janela inicial.

## Rodar à mão

```bash
# uma vez, sem reagendar (de backend/, no host ou no LXC)
perl script/edumaps.pl minion job -e dados_abertos_monitor -a '[{"manual":1}]' -q default

# no Docker local: o `docker exec` não herda o PERL5LIB do worker; use o do processo 1
docker exec edumaps-minion sh -c 'env $(tr "\0" "\n" < /proc/1/environ | grep ^PERL5LIB=) \
  perl ./script/edumaps.pl minion job -e dados_abertos_monitor -a "[{\"manual\":1}]" -q default'
```

A cadeia diária começa sozinha no boot do worker (um job `inactive` agendado
para as 03:00); `$app->dados_abertos_monitor_start` faz o mesmo à mão.

## Interpretar o relatório

Cada execução fica em `analytics.monitoramento_execucoes`. O status é `ok`,
`erro` ou `sem_chave`, e a coluna `relatorio` guarda o JSON do dia:

```json
{ "execution_date": "2026-12-13", "since": "2026-12-12",
  "new_datasets_found": 3, "updated_datasets_found": 1, "consultas": 74,
  "items": [ { "dataset_id": "…", "title": "…", "organization": "…",
               "relevance_score": 85, "category": "financiamento",
               "reason": "termo educacional ('pnae'); organização FNDE; formato CSV; granularidade municipal",
               "url": "https://dados.gov.br/dados/conjuntos-dados/…",
               "last_modified": "2026-12-12", "novo": true,
               "recommended_action": "avaliar_inclusao" } ] }
```

O histórico fica em `analytics.datasets_monitorados`, com uma linha por
(conjunto, versão dos metadados): a mesma versão nunca se repete, e uma versão
nova entra de novo. O estado fica em `analytics.monitoramento_estado`
(`ultima_execucao_ok`, `ultimo_erro`).

```sql
-- os candidatos dos últimos 30 dias
SELECT registrado_em::date, score, categoria, titulo, organizacao, url, motivo
  FROM analytics.datasets_monitorados
 WHERE acao = 'avaliar_inclusao' AND registrado_em > now() - interval '30 days'
 ORDER BY score DESC, registrado_em DESC;
```

### A pontuação (0 a 100, regras fixas)

| Critério | Pontos |
|---|---|
| título, descrição ou tags com termo educacional (educação, escola, IDEB, SAEB, INEP, FNDE, Fundeb, PDDE, PNAE, PNATE, salário-educação, matrícula, creche…) | +30 |
| organização INEP, FNDE, MEC, IBGE, Tesouro ou CGU | +25 |
| recurso em CSV, JSON ou API | +15 |
| granularidade municipal, ou menção a escola, município, UF, código INEP ou IBGE | +15 |
| variável financeira (valor, repasse, gasto, orçamento, despesa, receita, transferência) | +10 |
| fonte já mapeada em `/fontes` (pela sigla, como SIOPE, ou pelo nome, como "Censo Escolar") | −20 |
| dados atualizados há mais de 2 anos | −10 |

A ação: **`avaliar_inclusao`** com 70 pontos ou mais (é o que vai para o
aviso), **`monitorar`** de 40 a 69 e **`ignorar`** abaixo de 40. A categoria é
a primeira regra que casa, nesta ordem: `indicador_qualidade`,
`financiamento`, `infraestrutura`, `gestao_escolar`, `territorio_populacao`;
sem nenhuma, `outro`. Os termos ficam em
`EduMaps::Model::DadosAbertosMonitor` (`@TERMOS`, `@EDUCACAO`, `@CATEGORIAS`).

## Falhas

Erro de rede, HTTP diferente de 2xx ou chave recusada (401/403): a execução
fica com `status = 'erro'` e a mensagem, **nada** é gravado em
`datasets_monitorados` e `ultima_execucao_ok` **não avança**. A cadeia diária
segue, e a execução seguinte coleta desde o mesmo ponto. O log é uma linha
JSON por execução (`{"evento":"dados_abertos_monitor","status":…,"novos":…,
"atualizados":…,"avaliar":…,"consultas":…,"segundos":…}`).

## Limites

- Cerca de 30 termos e 6 organizações, com até 5 páginas cada: um conjunto que
  não casa com nenhum termo nem é dessas organizações não aparece.
- Até 200 detalhes por execução; acima disso, o item é classificado só pelo
  título e pela organização.
- Uma pausa de 0,3 s entre consultas, por gentileza com o portal.
- Fora do escopo: ingestão, fichas em `/fontes`, LLM, portais estaduais e
  municipais, e tela no frontend.
