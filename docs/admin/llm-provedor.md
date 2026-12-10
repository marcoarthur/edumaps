# O provedor de LLM: o Ollama local, com detecção e fallback (#815)

Quem usa o modelo de linguagem é o serviço analítico (R): o **Assistente do
Censo** e a **redação dos relatórios do território**. A escolha do provedor
fica em `analysis/edumapsr/R/llm-provider.R`. A chamada em si é do `ellmer`
(`chat_llm()`).

## A ordem

1. **O Painel de Configuração** (`integrations.assistant_censo.provider`,
   `model`, `url`, `api_key`): a escolha explícita do administrador.
2. **As variáveis de ambiente** do serviço analítico (`EDUMAPS_LLM_*`).
3. **A detecção do Ollama**, no modo `auto`: o padrão quando nada é escolhido.
4. **O remoto** (`EDUMAPS_LLM_REMOTE_*`), quando o Ollama não está disponível.

Uma escolha explícita (`ollama`, `gemini`, `openai`, `groq`, `mock`) não faz
detecção nem fallback: o erro sobe como antes.

## Variáveis

| Variável | Padrão | O que faz |
|---|---|---|
| `EDUMAPS_LLM_PROVIDER` | `auto` | `auto`, `ollama`, `gemini`, `openai`, `groq`, `mock` ou `remote` (o remoto do `auto`, sem detecção) |
| `OLLAMA_HOST` | `http://localhost:11434` | o Ollama do `auto` e do `ollama`; aceita `host:porta` ou URL; `0.0.0.0` vira `127.0.0.1` |
| `OLLAMA_MODEL` | `qwen3.5:9b` | o modelo do Ollama |
| `EDUMAPS_LLM_REMOTE_PROVIDER` | `gemini` | o provedor remoto do `auto` |
| `EDUMAPS_LLM_REMOTE_MODEL`, `EDUMAPS_LLM_REMOTE_URL` | o padrão do provedor | o modelo e a URL do remoto |
| `EDUMAPS_LLM_REMOTE_API_KEY` | a chave do Painel ou `EDUMAPS_LLM_API_KEY` | a chave do remoto; sem chave, o `auto` não tem remoto |
| `EDUMAPS_LLM_DETECT_TIMEOUT_MS` | `500` | o timeout da detecção |
| `EDUMAPS_LLM_DETECT_TTL` | `60` | quantos segundos o resultado da detecção vale (cache por host) |
| `EDUMAPS_LLM_MODEL`, `EDUMAPS_LLM_URL`, `EDUMAPS_LLM_API_KEY` | — | o provedor explícito, como antes |

## O modo `auto`

- **A detecção** é um `GET {OLLAMA_HOST}/api/tags` com timeout de 500 ms. Ela
  confere se o modelo está na lista (`granite4.1` casa com `granite4.1:latest`).
  - Roda na primeira chamada, nunca na subida do serviço, e o resultado fica
    em cache por 60 s.
- **Ollama no ar e com o modelo:** é ele que responde.
- **Fora do ar, ou sem o modelo:** o remoto, se tiver chave. Sem remoto, o
  Assistente responde 502 com o motivo no log. O relatório cai no resumo
  automático, como já fazia com o LLM fora do ar.
- **O Ollama passou na detecção mas falhou na chamada** (timeout, erro do
  modelo): a pergunta é refeita **uma vez** no remoto. Um erro do pedido (400)
  não troca de provedor.

## Como saber quem respondeu

- **O log do serviço analítico:**
  `[edumapsAnalytics] LLM: provedor=ollama modelo=qwen3.5:9b motivo=auto: ollama disponível`.
  Outros motivos: `auto: ollama fora do ar em … (…); usando o remoto`,
  `auto: modelo … ausente no Ollama em …; usando o remoto`,
  `auto: o Ollama falhou na chamada (…); refeito no remoto`, `painel: gemini`,
  `ambiente: ollama`.
- **A resposta do `/ask`** traz `llm = {provider, model, motivo}`, e a do
  relatório, `provedor`.
- **Na tela do Assistente** (#818): "Respondido por <modelo> (modelo local ou
  remoto)" em cada resposta. No modo `auto`, um aviso amarelo (toast) diz o
  modelo, o provedor e o porquê.
- **Uma chave do Gemini salva no Painel, com o provedor vazio, é o remoto do
  `auto`:** o Ollama local responde primeiro. Para usar sempre o Gemini,
  escolha `gemini` em Provedor.

## Por ambiente

- **Docker local** (`docker-compose.yml`, serviço `analytic`):
  `EDUMAPS_LLM_PROVIDER=auto`, `OLLAMA_HOST=http://host.docker.internal:11434`
  (com `extra_hosts: host.docker.internal:host-gateway`) e
  `OLLAMA_MODEL=qwen3.5:9b`.
  - O Ollama do host precisa escutar fora do loopback (`OLLAMA_HOST=0.0.0.0:11434`
    na unidade systemd, como no `ubaxala`).
  - O remoto é opcional, pelo `.env` (`EDUMAPS_LLM_REMOTE_API_KEY`). Para
    trocar o host do Ollama, use `EDUMAPS_OLLAMA_HOST` no `.env`: o nome não
    colide com o `OLLAMA_HOST` do shell.
- **LXC:** sem mudança. O Rexfile grava `EDUMAPS_LLM_PROVIDER=gemini`
  (explícito) no `.Renviron`, porque não há Ollama nos contêineres. Para usar
  um Ollama na rede, grave `EDUMAPS_LLM_PROVIDER=auto`, `OLLAMA_HOST=…`, e a
  chave do Gemini em `EDUMAPS_LLM_REMOTE_API_KEY` (ou no Painel).

## Diagnóstico

```bash
# o Ollama visto de dentro do contêiner
docker exec edumaps-analytic Rscript -e 'str(edumapsAnalytics:::llm_sonda_ollama(edumapsAnalytics:::llm_ollama_host(), 0.5)[c("ok","erro")])'
# qual provedor o auto escolhe agora
docker exec edumaps-analytic Rscript -e 'str(edumapsAnalytics:::llm_info(edumapsAnalytics:::llm_resolver(edumapsAnalytics:::chat_config())))'
# o log
docker logs edumaps-analytic 2>&1 | grep "LLM:"
```

A GPU do host para o Ollama está em [ollama-gpu-nvidia.md](ollama-gpu-nvidia.md).

## Qualidade dos modelos locais (2026-12-09, `ubaxala`)

Pergunta: "Quantas escolas municipais em funcionamento há em Taubaté no Censo
mais recente?".

| Modelo | Resultado | Tempo |
|---|---|---|
| `granite4.1:8b` | não montou um SQL aceito pelo validador; respondeu que não conseguiu | 66 s |
| `qwen3.5:9b` (o padrão, decisão do developer) | SQL certo; **127 escolas** (o mesmo do painel da rede) | 68 s |

## A conferência do Assistente (#818)

Perguntas de P1/P2 cuja resposta certa os painéis já mostram. O gabarito sai
do banco na hora, pela mesma consulta do painel. A resposta acerta se traz
todos os números do gabarito. O CI não tem modelo de linguagem, então a
conferência roda à mão, contra o provedor configurado:

```bash
docker exec edumaps-analytic Rscript /pkg/inst/scripts/conferencia-assistente.R 35211576 /tmp/conferencia.md
docker exec edumaps-analytic cat /tmp/conferencia.md
```

São oito perguntas, em `R/chat-conferencia.R`:
- a pré da escola, na primeira e na última edição;
- o total da escola;
- as escolas com pré na cidade;
- as escolas municipais;
- a creche da rede;
- a pré da rede, na primeira e na última edição;
- as crianças da idade da pré na edição mais recente;
- as crianças da idade da pré na última edição que já nasceu.

### Resultado: `qwen3.5:9b` local (2026-12-09, EMEI Albertina, Taubaté)

**4 de 8.**

Acertou:
- a pré da escola em 2023 e 2025 (133 → 99; antes do #818, errava);
- o total da escola (229);
- as escolas municipais em funcionamento (127);
- as crianças da idade da pré em 2029 (6.436).

Errou:
- as escolas com pré: desistiu, com a resposta vazia;
- a creche da rede municipal: 7.189, a soma de todas as redes, em vez de 5.673;
- a pré da rede em 2023 e 2025: devolveu um modelo de tabela com "[valor a ser preenchido]";
- as crianças da idade em 2025: resposta vazia.

O modelo local varia de uma rodada a outra. Por isso a tela diz quem respondeu e que os painéis são a referência. Para comparar com outro provedor, rode o script com `EDUMAPS_LLM_PROVIDER=gemini` e a chave em `EDUMAPS_LLM_API_KEY` no contêiner. O script não lê o Painel.

## O embedding das normas (#839)

O embedding dos trechos das normas do PDDE e da descrição da ação usa o
**`bge-m3`** (1024 dimensões), pela mesma escolha do provedor: o Ollama local
se ele responde e tem o modelo; senão, um remoto **compatível com a API de
embeddings da OpenAI** (`POST <url>/embeddings`). O provedor de chat (Gemini,
Groq) não entra: o modelo do vetor é um só, e o vetor de um modelo não se
compara com o de outro.

| Variável | Padrão | O que faz |
|---|---|---|
| `EDUMAPS_EMBED_PROVIDER` | `auto` | `auto`, `ollama`, `remote` ou `mock` (testes) |
| `EDUMAPS_EMBED_MODEL` | `bge-m3` | o modelo no Ollama (`ollama pull bge-m3`, cerca de 1,2 GB) |
| `EDUMAPS_EMBED_REMOTE_URL` | — | a base do remoto (ex.: `https://…/v1`) |
| `EDUMAPS_EMBED_REMOTE_MODEL` | `BAAI/bge-m3` | o nome do modelo no remoto |
| `EDUMAPS_EMBED_REMOTE_API_KEY` | — | a chave do remoto |

O log diz quem respondeu:
`[edumapsAnalytics] embedding: provedor=ollama modelo=bge-m3 motivo=auto: ollama disponível`.
Sem Ollama com o modelo e sem remoto, a rota `normas/embed` responde 503 com
o motivo, e a busca nas normas segue só pelo texto (o `modo` da resposta diz
`texto`).

Se o remoto for um serviço de fora, a descrição da ação sai do servidor. Por
isso a busca e a classificação nas normas (#839) usam **só o local** enquanto
o Painel não liga "Normas do PDDE: permitir o provedor remoto" (Integrações ›
Assistente do Censo). Sem o Ollama, o embedding da ação falha e a busca segue
só pelo texto; a classificação responde 503 e diz por quê.

A classificação desliga o raciocínio ("thinking") do modelo local
(`reasoning_effort: none`): com ele, o `qwen3.5:9b` leva minutos por ação.
`EDUMAPS_DIRETRIZES_RACIOCINIO=1` liga (detalhes em
`docs/analises/diretrizes.md`).

