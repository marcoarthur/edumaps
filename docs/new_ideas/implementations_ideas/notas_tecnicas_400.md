# Nota técnica 400: a resposta confiável do Assistente do Censo e o vídeo dele (#1095)

Ciclo de 2026-12-29, depois da nota 399. Achados AC-01, AC-02 e AC-04 da
rodada AC (P1 e P2). PRs #1097 (a correção) e #1098 (o vídeo), mergeados com
o OK do developer depois da validação visual e do CI verde. Decisões do
developer no plano: **aviso na tela** para o número sem fonte e o raciocínio
do modelo **decidido pela medição**. No meio, o developer pediu a ferramenta
pronta da escola no mesmo PR. O LXC está fora desde 25/12: validado só no
Docker local, com o modelo local (Ollama, qwen3.5:9b).

## O que foi construído

- **Ferramentas prontas no Assistente**, com a mesma fonte dos painéis:
  - `ideb`: o IDEB da escola, o oficial do INEP das redes municipal e estadual do município (#925) e a média das escolas, cada um dito, na edição mais recente com nota de cada etapa;
  - `escola`: as matrículas por etapa nas edições da série do Censo e os professores da edição mais recente, com a formação;
  - `colunas`: as colunas de uma tabela do dicionário, no lugar do `SELECT * LIMIT 1` que o prompt mandava usar.
- **`SELECT *` recusado** na `run_sql`. As 237 colunas custavam minutos de modelo, e o número errado casava com alguma outra coluna.
- **Todas as consultas** da resposta registradas e listadas na conferência ("Ver as N consultas executadas"). Antes, a tela mostrava só a última.
- **Texto vazio com resultado** vira um resumo curto do resultado. Sem ele, a tela diz que o modelo não redigiu e mostra a tabela.
- **Números sem fonte**: os números do texto que não aparecem em nenhum resultado viram um aviso amarelo.
- `EDUMAPS_CHAT_RACIOCINIO=0` desliga o raciocínio no Ollama (fica ligado).
- **Vídeo `assistente-censo`** (1 min 12 s): a diretora pergunta o IDEB e a matrícula. O aviso apareceu de verdade, num número que o modelo inventou.

## Medição (as 10 perguntas da rodada AC)

| | Certas | Vazias | Tempo |
|---|---|---|---|
| Antes (rodada AC) | 4 | 4 | 31–359 s |
| Com raciocínio, sem `escola` | 4 | 0 | 19–145 s |
| Sem raciocínio, sem `escola` | 3 | 0 | 10–68 s |
| **Com raciocínio e `escola`** | **6** | **0** | **17–148 s** |

Acertam sempre as perguntas que as ferramentas prontas cobrem. As outras, de SQL livre, acertam numa rodada e erram na outra: as crianças da creche acertaram na rodada e erraram depois, e a lista das escolas mais baixas errou sempre. O PDDE ficou para a #1096. O provedor remoto não foi medido: não mandamos pergunta a LLM externo.

## Decisões de design

- **Ferramenta pronta onde a pergunta é frequente, não um prompt maior.** Ler a tabela certa e filtrar pela escola é o que o modelo de 9B errava. A consulta pronta acerta, é pequena e cabe na checagem dos números.
- **A checagem avisa, não corrige.** Ela compara cada número do texto com os valores, as somas de coluna e, nos resultados pequenos, as diferenças entre dois valores, na tolerância do arredondamento escrito. Ficam fora o percentual, o ano, o inteiro até 10 e o código de 7 dígitos ou mais. Ela deixa passar um número errado que coincida com outra coluna de uma consulta grande: por isso as ferramentas prontas devolvem poucas colunas.
- **Raciocínio ligado.** Sem ele, as respostas saem até 5 vezes mais rápidas e acertam menos (3 contra 4, sem a `escola`). Com ele, todas couberam no limite de 300 s do backend.
- **O vídeo com uma escola real.** O Assistente lê a base do Docker local, não a de fixtures. A escola de Taubaté (35457197) está nas duas, com dados públicos; a conta da diretora é fictícia e fica só no banco de fixtures.

## Ambiente

Ao recriar o `analytic`, o `docker compose up -d` recriou o `db`. Os dois workers do Minion caíram e ficaram ~45 min parados durante a validação visual: uma pergunta do developer passou dos 300 s. Conferir os workers depois de qualquer `up -d`.

## Pendências

- **#1096** (AC-03): o PDDE da escola no Assistente.
- **AC-05**, decisão do developer: o Assistente pela conta da rede, ou a ajuda corrigida para só gestor.
- As perguntas de SQL livre seguem instáveis no modelo local. Candidatas a ferramenta pronta: as crianças da idade, as escolas da rede pelo IDEB, a folha da rede.
- **Deploy no LXC na volta (~06/01):** #1069 a #1094, e agora #1097 e #1098. `deploy_db_dev` (das #1093 e #1094) e `deploy_analytics_dev`.

## Adendo: o PDDE da escola no Assistente (#1096, PR #1099)

Mergeado no mesmo dia com o OK do developer, depois do CI verde. É o AC-03 da rodada.

- **Ferramenta pronta `pdde`:** os repasses da escola na mesma fonte do painel do PDDE (`analytics.pdde_escola_mes`). Traz o total e os meses com repasse por ano, o mês a mês e o ano aberto pela regra da #1077.
- **Sem a UEx ligada,** a ferramenta manda o modelo dizer que não sabe, e não R$ 0. É a regra da linha do tempo do PDDE.
- **Medição:** a pergunta do PDDE passou de "não disponível" a R$ 10.018,00 em 2025, em 3 repasses, em 18 s; confere com o painel. As outras ficaram como antes. A da matrícula, desta vez, não chamou a `escola`: variação do modelo local.
- **Sem demo nova:** a tela não mudou.

## Adendo: a rodada AE e o IDEB só da última edição (#1100, PR #1102)

A rodada AE fez 9 perguntas novas, numa segunda escola (Barreiras, BA). Acertaram 4 e meia, e achou-se:
- **AE-01:** o IDEB de 2009 saía como de 2025;
- **AE-02:** "2 professores sem licenciatura" quando eram zero, sem aviso.

O PR #1102 foi mergeado com o OK do developer, depois do CI verde.

- **A ferramenta `ideb` lê só a edição mais recente.** As etapas sem nota nela vêm de uma consulta à parte, com o ano da última nota e sem o número. A regra anterior, "a última nota de cada etapa", parecia generosa: dava um número a toda etapa. Mas o modelo apaga o ano, e um número velho vira um número de hoje.
- **Frases prontas em vez de JSON.** Com o JSON, o modelo de 9B trocava a etapa e a rede de linha. Com uma frase por linha, que junta quem, a rede, a etapa e o ano, acertou 5 de 5.
- **Os inteiros pequenos entram na conferência quando todas as consultas são de ferramentas prontas.** São poucas colunas, e o "2" errado não casa por acaso. Com SQL livre, eles seguem de fora: senão, "as 5 escolas" viraria aviso. A marca `pronta` vai em cada consulta.
- **Medição:** a rodada AE passou de 4 certas e meia para 7 de 9, e as 6 perguntas da escola da rodada AC acertaram as 6. As duas que seguem erradas são contagens da rede: AE-03, #1101, que depende do AC-05.
