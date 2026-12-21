# Nota técnica 370: a folha do LXC (#1024 a #1026)

Ciclo de 2026-12-19 e 2026-12-20, depois da nota 369. A auditoria de telas
(#1015) achou três páginas que abriam com erro no LXC: o painel financeiro
da escola e o dinheiro do município davam 504 (#1025, #1024), e o piso dizia
"sem folha" para municípios com folha (#1026). O developer pediu para validar
no LXC antes do merge. PR #1027, mergeado com o OK do developer.

## O que foi construído

- **O painel financeiro deixou de agregar a folha bruta.** A lista de
  municípios com folha (a "cobertura") fazia `GROUP BY` nas 32,6 mi de linhas
  a cada painel. Agora lê a `analytics.mv_folha_mes` e só é calculada quando a
  escola não tem folha, o único caso em que a tela a mostra.
- **Os rótulos da folha de 2025.** A carga nacional da folha no LXC (30,9 mi
  de linhas, 5.308 municípios) entrou por fora do job do SIOPE, com o `tipo`
  e o `mes` quebrados (`Profissionais do magistï¿½rio`, `Marï¿½o`). Tudo que
  filtra o magistério via 13 municípios. A change `remuneracao_rotulos` cria
  `clean.corrige_rotulos_remuneracao(cod)`; o verify falha se sobrar rótulo
  quebrado. O job do SIOPE passa a consertar também o mês.
- **`db/corrige_rotulos_folha.sh`:** o conserto por município numa base
  grande, antes do deploy da change. Numa transação só, as 31 mi de linhas
  não cabem nos 8 GB livres do LXC. O script tira os índices secundários
  durante o conserto (sem eles a atualização é HOT e não reescreve 8
  índices), faz `VACUUM` a cada 3 mi de linhas, recria os índices e
  recalcula as MVs da folha uma por vez, com `temp_file_limit`.
- **A `folha_escola_ano` em pedaços de 4 dígitos do INEP e as medianas
  depois da agregação** (change `folha_escola_ano_pedaco_menor`).

## Decisões e o que se aprendeu

- **O estouro de temporário não era o tamanho do pedaço.** Com 2, 3 e 4
  dígitos a recarga passava de 2,5 GB de temporário. Forçar o plano por
  chamada (`plan_cache_mode`) também não resolveu. Rodando os 969 pedaços um
  a um, só um falhava: o de 2025 com o código 99999998, que não é escola
  (32.648 pessoas de 638 municípios). A lista das medianas por pessoa
  (`mds_base_40h`, 30 mil números) era juntada a cada uma das 234 mil linhas
  por pessoa e mês e depois ordenada. Juntada uma vez por escola, depois da
  agregação, o resultado é o mesmo (md5 da tabela igual) e o maior pedaço
  usa 78 MB.
- **Medir pedaço a pedaço antes de diminuir o pedaço.** Duas rodadas de 40
  minutos foram gastas em hipóteses de tamanho. O diagnóstico certo veio da
  rodada com uma transação por pedaço, que também preenche a tabela com o
  que passa.
- **O plano no `sqitch.plan` ficou com a nota "3 dígitos".** Editar a nota
  mudaria o `change_id` de uma change já deployada; o comentário do deploy
  diz o que vale.

## Números (LXC, 20/12)

| | Antes | Depois |
|---|---|---|
| Municípios com o salário da rede (`mv_salario_rede_md`) | 13 | 5.306 |
| Rótulos quebrados na folha | 27,4 mi de linhas | 0 |
| `folha_escola_ano`, 2025 | falhava no temporário | 95.200 escolas em 45 min |
| Painel financeiro da escola | 504 (> 60 s) | 1,0 a 1,8 s |
| Piso (Cuiabá / São Paulo) | "sem folha" | 0,7 a 4,3 s / 15 a 21 s |
| Dinheiro do município (Cuiabá / São Paulo) | 504 | 7,4 a 7,6 s / 26 a 27 s |

## Pendências

- **#1024 segue aberta:** São Paulo leva 26 s no dinheiro do município. São
  cerca de 10 agregados por pessoa e mês sobre a folha bruta; pré-calcular
  por rede é uma refatoração maior.
- Tirar o `pendente` do piso, do financeiro e do dinheiro na auditoria de
  telas (`paginas.json`) depois de uma nova rodada da auditoria.
- 2.533 nomes da folha de 2025 perderam acentos na carga (sem conserto: não
  há como recuperar a letra).
