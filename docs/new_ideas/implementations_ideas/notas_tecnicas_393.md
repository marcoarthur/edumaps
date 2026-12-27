# Nota técnica 393: o contexto do IDEB no cache compartilhado (#1082)

Ciclo de 2026-12-27, depois da nota 392. Achado BU-02 (atrapalha; P2,
P4) da rodada BU, a primeira fora do fio "até que mês". PR #1083,
mergeado com o OK do developer. O LXC está fora desde 25/12: medido só no
Docker local.

## O que foi construído

- Os fatores da síntese do contexto do IDEB (o coeficiente, o intervalo por bootstrap e a parcial) passam a ser guardados em `analytics.analysis_cache`, o cache das análises do R, já compartilhado entre os processos (sem migração).
- A chave é o SHA-1 da **entrada**: as linhas das escolas (o INEP, o IDEB e os fatores), os anos, a semente e os parâmetros do método (`$VERSAO`, `$REPS`, `$MIN_ESCOLAS`, `$NO_LIMITE`). Expira em 30 dias.
- O job da comparação entre as redes (`calcular_uf`) aquece também a rede estadual de cada município.

## Decisões de design

- **A chave pela entrada, não pela rede.** O bootstrap é determinístico (semente fixa por rede e etapa), então a mesma entrada dá o mesmo resultado. Com a chave na entrada não há invalidação a manter: carga nova, chave nova. Uma chave por rede e edição deixaria passar uma recarga na mesma edição.
- **Otimizar o laço foi descartado.** Mantendo o resultado igual bit a bit (a mesma ordem das somas), o ganho em Perl puro foi de 22%. Fazer a conta em C ou com PDL mudaria a ordem dos ponto flutuantes e pediria uma dependência nova.
- **O cache de cada processo fica.** `%CACHE` (10 min) continua na frente: 0,004 s quando o pedido cai no processo que já fez a conta.
- **A falha do cache não derruba a resposta.** Num savepoint quando há transação aberta: os testes e o job chamam `sintese` dentro de transações.
- **Os booleanos voltam como `\1`/`\0`.** A frase de leitura testa `$f->{confirma} && !${ $f->{confirma} }`: `\0` é uma referência (verdadeira), e o falso do JSON é falso. Sem a conversão, Salvador perdia o "contrária ao que a literatura espera" na frase.
- **Texto em caracteres nos dois sentidos.** A conexão tem `pg_enable_utf8 => 1`: gravar o JSON em bytes (`encode_json`) codificava os acentos duas vezes.

## Números (base local, pela API, 4 workers)

| Rede | 1ª visita | seguintes |
|---|---|---|
| São Paulo | 9,7 s | 0,32–0,37 s (0,004 s no cache do processo) |
| Rio de Janeiro | 11,1 s | 0,25–0,28 s |

20 combinações (5 capitais × 2 redes × 2 etapas): o lido do cache é igual ao da conta.

## O que deu errado

- As duas armadilhas acima (os acentos e os booleanos) passaram pela primeira conferência. A comparação em JSON canônico das 20 combinações as achou antes do commit.
- O primeiro teste de "falha dentro da transação" usava um `LOCK` da própria sessão e não falhava nada; trocado por renomear a tabela dentro da transação (desfeito no rollback).

## Pendências

- **A primeira visita** de uma rede grande segue lenta até o job aquecer o cache, e o job não é agendado: rodar `refresh_contexto_ideb_redes => []` depois do deploy e de cada carga.
- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080 e #1083; sem `deploy_db_dev`. Medir lá.
- #1081 (BU-01) aberta; FV-02 (decisão do developer).
