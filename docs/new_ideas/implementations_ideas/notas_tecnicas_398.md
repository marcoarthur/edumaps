# Nota técnica 398: os relatórios na edição mais recente do IDEB e o pino do eduBR (#1091)

Ciclo de 2026-12-28, depois da nota 397. Achados RT-01 e RT-02 (atrapalham;
P1 e P2) da rodada RT. PR #1093, mergeado com o OK do developer depois do CI
verde. Para tirar a edição fixa de 2023 do motor, foi preciso mudar o eduBR:
o developer autorizou, só para esta issue, o PR marcoarthur/eduBR#182 e a
tag `v0.1.0`. O LXC está fora desde 25/12: validado só no Docker local.

## O que foi construído

- **eduBR v0.1.0.** A edição mais recente do IDEB sai de `eduBR_ultima_edicao_ideb()` (2025); as ferramentas do pacote (o IDEB agregado, a regressão das escolas) passam a usá-la como padrão, e as mensagens e os prompts dizem 2005–2025. É a primeira versão semântica do pacote, com `NEWS.md` e tag anotada.
- **O pino do eduBR.** `analysis/edumapsr/inst/edubr.lock` guarda o repositório, a tag e o commit. O Dockerfile do `analytic`, o CI (`analytics-tests.yml`) e o Rexfile leem o commit desse arquivo; o `Remotes` do `DESCRIPTION` repete o commit, porque o R não lê outro arquivo. `t/06-tools/edubr_lock.t` falha se os dois divergirem ou se um deles voltar a ter o SHA escrito à mão.
- **A versão em uso, à vista.** `edubr_versao_info()` compara o commit instalado (`RemoteSha`) com o fixado (`confere`). Aparece em três lugares: no `/health` do serviço analítico, no `rastreio` e no rodapé de cada relatório ("eduBR 0.1.0 (ea9b2c1)"), e em `/fontes` (rota `/api/fontes/motor`).
- **Os relatórios na edição mais recente.** `REPORT_IDEB_ANO` virou `report_ideb_ano()`, que pergunta ao eduBR. Todos os temas e todos os capítulos da EDA passaram a usar 2025, e a fonte do histórico e da tendência diz a faixa da série.
- **O IDEB oficial no município.** O tema "IDEB do território" mostra o IDEB que o INEP publica para a rede municipal ao lado da média das escolas, e chama a média pelo nome.
- **A edição de cada IDEB na tabela das redes.** A change `rede_escolas_ano_ideb_etapa` acrescenta à `analytics.mv_rede_escolas` a edição de cada etapa. A tabela escreve "4,6 (2011)" quando a rede não teve nota na mais recente, e "média das escolas" onde o INEP não divulga o IDEB da rede.
- **"Minha escola" sem a etapa que saiu.** Os números do alto mostram só as etapas ofertadas; a nota antiga fica na tabela, marcada.
- **Ajuda** `docs/ajuda/gestor/relatorios-do-territorio.md` (o detalhe da rodada) e a ficha atualizada.

## Decisões de design

- **A edição vem do eduBR, não da base.** A rodada propôs ler a última edição da base. Mas as ferramentas do eduBR recusam uma edição que não conhecem, e a constante do relatório só mascarava isso. Com a edição no pacote, uma edição nova chega com uma versão nova dele, num PR que diz qual.
- **Um arquivo de pino, e um teste para o literal.** Havia três cópias do SHA (Dockerfile, CI, Rexfile) e o `Remotes` sem versão. A fonte da verdade ficou num só lugar. Onde não dá para ler o arquivo (o `DESCRIPTION`), o teste trava a divergência.
- **O oficial ao lado da média, não no lugar dela.** Escola a escola, a média é o que o relatório consegue decompor. O oficial é o que o resto do produto mostra (#925). Os dois juntos, com o nome de cada um, respondem à pergunta da técnica sem esconder a conta.
- **A edição por etapa na MV, não no relatório.** A `redes_municipio` do eduBR devolve todas as colunas da MV, então a edição chega ao relatório sem mudar o pacote.
- **O oficial por rede (municipal e estadual), uma chamada cada.** Sem filtro, a UF grande passava do teto de linhas e virava cinco chamadas.

## Medido na base local (Taubaté, anos iniciais)

| Número | Antes | Depois |
|---|---|---|
| IDEB do território | 6,1 (média, 2023) | 6,4 (média, 2025) e 6,4 (oficial, 2025) |
| Rede estadual, anos iniciais | 4,6 | 4,6 (2011) |
| Privada, ensino médio | 6,75 | 6,8 (2017, média das escolas) |
| Cartão da "Minha escola" | anos finais 2007 | só anos iniciais 2025 |

O relatório do município leva de 10 a 14 s e a EDA, ~31 s, como antes.

## Pendências

- **RT-03 → #1092** (a EDA pela conta da rede), depois desta.
- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084, #1086, #1089, #1090 e #1093. **Agora com `deploy_db_dev`** (a change na `mv_rede_escolas`; reinicia o Postgres) e `deploy_analytics_dev` (o eduBR no commit do pino). Depois, `refresh_contexto_ideb_redes => []`.
- No host, o Minion do perlbrew (12.0) não abre o banco local migrado pelo Minion do contêiner (13.02). `gestor/relatorios.t` e `relatorio_gerar.t` só rodam no CI até atualizar o do host.
