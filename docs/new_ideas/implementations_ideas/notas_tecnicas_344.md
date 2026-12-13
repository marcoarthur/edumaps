# Nota técnica 344: a vigia diária do dados.gov.br (#885)

Ciclo de 2026-12-13, depois da nota 343. O developer pediu, em uma spec, um job que monitore o Portal Brasileiro de Dados Abertos e classifique as fontes candidatas, sem carregar dado nenhum. A PR #886 entregou.

## O que foi construído

- **A task Minion `dados_abertos_monitor`:** todo dia às 03:00 de Brasília, autorreagendável (o padrão da `planos_alertas`), com lock e `{manual:1}` para rodar uma vez.
- **O modelo `EduMaps::Model::DadosAbertosMonitor`:** coleta, classifica e grava, nesta ordem.
  - A coleta usa cerca de 30 termos e 6 organizações (INEP, FNDE, MEC, IBGE, Tesouro, CGU), com até 5 páginas cada, uma pausa de 0,3 s entre consultas e até 200 detalhes por execução.
  - A classificação segue as regras da spec, de 0 a 100: o tema (+30), o órgão (+25), o formato (+15), a granularidade (+15), o dinheiro (+10), "já em `/fontes`" (−20) e "velho" (−10). O motivo diz cada ponto.
- **Três tabelas em `analytics`:**
  - o estado por portal;
  - as execuções, com o relatório JSON do dia;
  - o histórico dos conjuntos, com uma linha por (conjunto, versão dos metadados).
- **O aviso:** pelo bot do Telegram, só quando há item para "avaliar a inclusão" (70 pontos ou mais).

## Decisões

- **A API real, não a da spec.** A CKAN (`package_search`) devolve 401: o portal migrou para uma API própria, com o OpenAPI público em `/v3/api-docs`. Essa API exige uma chave pessoal no cabeçalho `chave-api-dados-abertos`.
- **O filtro por data é feito no job.** A lista da API nova não filtra por data. O job compara as datas `ultimaAlteracaoMetadados` e `ultimaAtualizacaoDados` com a última execução boa. Na primeira execução, a janela é de 7 dias.
- **"Novo" contra "atualizado":** o conjunto é novo quando foi catalogado depois da última execução boa.
- **A deduplicação é pela versão dos metadados.** A mesma versão de um conjunto nunca se repete. Uma versão nova entra de novo, e o histórico guarda as duas.
- **Uma falha não avança o estado.** Com erro de rede, HTTP fora de 2xx ou chave recusada, nada é gravado no histórico, e a execução seguinte refaz desde o mesmo ponto. Sem a chave, a execução fica `sem_chave`, com o motivo, e nada é consultado.
- **"Já mapeado" pelo catálogo de `/fontes`:** pelas siglas (SIOPE, SICONFI…) e pelos nomes ("Censo Escolar"). Os órgãos (INEP, IBGE, FNDE, MEC, CGU) não contam como fonte, para não descontar o próprio critério do órgão.
- **Termo só inteiro, sem acento:** "escolaridade" não casa com "escolar".
- **A chave fica cifrada no Painel de Configuração**, como as outras, e não numa variável de ambiente. Isso permite trocá-la sem deploy.

## Testes

- `t/05-tasks/dados_abertos_monitor.t`: 50 asserções contra uma API simulada (Mojolicious no próprio UserAgent, sem rede), com uma fonte só do teste. Cobre a classificação; sem chave; a coleta incremental; a versão nova; a deduplicação; o erro da API mantendo o estado; o aviso só com candidato; e a agenda.
- Suíte do backend: 276 arquivos, 2.614 testes. O CI pegou o `Time::Local` fora do `cpanfile`, e ele foi declarado.
- Docker local: o job ficou agendado para as 03:00, e a execução manual registrou `sem_chave` sem consultar o portal.

## Pendências

- A chave da API, que só o developer pode gerar.
- Liberar `admin_notification` no bot do Telegram.
- O LXC, depois de 18/12.
- Se o volume justificar, a leitura pelo Assistente, como a spec previa para uma versão futura.
