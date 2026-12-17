# Nota técnica 358: o produto no LXC, as telas lentas da folha e do PDDE e o limite por consulta (#947, #948, #949)

Ciclo de 2026-12-17, depois da nota 357.
- **O deploy:** o LXC voltou em 16/12 e recebeu o deploy completo (219 de 219 changes), com os dados que faltavam copiados do banco local.
- **A rodada LX:** feita no produto ([`avaliacoes/2026-12-17-produto-no-lxc.md`](../../personas/publicos/avaliacoes/2026-12-17-produto-no-lxc.md)). Ela achou o que a base local escondia: no LXC, a folha do SIOPE (`clean.remuneracao_municipal`) tem 32,5 milhões de linhas, contra 857 mil no local, e as telas que a agregavam a cada pedido não abriam.
- **O fechamento:** o developer aprovou as issues e mergeou as três PRs em 17/12.

| PR | Issue | O quê |
|---|---|---|
| #950 | #947 | As telas da folha leem a folha agregada (`folha_agregada`) |
| #951 | #948 | O índice parcial do PDDE retido da UF (`pdde_eex_pendencia_idx`) |
| #952 | #949 | O limite de tempo por consulta nos pedidos web |

Também no ciclo, só de documentação:
- a regra do LX-05 no `AGENTS.md`: tela ou rota que agrega a folha é medida no LXC antes do merge;
- a rodada MP sobre a proposta do Mural Público da Escola, com a literatura e a spec v1.1;
- o épico #962 e as issues #953 a #961.

## O que foi construído

- **A folha agregada (#950).** Duas MVs com índice único, atualizadas pela `analytics.refresh_salario_rede()`, que já roda depois da carga do SIOPE:
  - `analytics.mv_folha_mes`: município, ano, mês e escola; 1.143.333 linhas no LXC;
  - `analytics.mv_folha_mes_municipio`: município, ano e mês; 62.901 linhas.

  Passam a ler delas `/fontes`, a página da cidade, a base de análise (dicionário, meses, cobertura, fechamento, CSV da folha dos municípios) e a comparação das redes (meses da folha, escolas sem folha).

  | Rota, no LXC | Antes | Depois |
  |---|---|---|
  | `/api/fontes` | > 180 s | 11,7 s |
  | comparar redes de GO | > 300 s | 7,7 s |
  | dicionário da base | > 180 s | 5,4 s |
  | CSV da folha dos municípios de GO | > 180 s | 5,7 s |

  A equivalência foi conferida no local, comparando as respostas do código antigo e do novo em dez casos. A única diferença é de formatação (`100.0` → `100`).
- **O PDDE retido (#951).** O `DBI::Profile` no LXC mostrou que a consulta das escolas com pendência da EEx respondia por 8,5 s dos 8,9 s da rota.
  - **A causa:** um regex no texto da prestação de contas que lia a `pdde_fnde_repasse` inteira (1,3 GB) para achar umas 1.700 linhas por exercício, quatro vezes por pedido.
  - **A correção:** um índice parcial com o mesmo predicado. A consulta isolada caiu de 3,5 s para 0,2 s.
  - **A rota:** GO foi de 62 s na rodada para 4,0 s na primeira chamada e 1,5 s nas seguintes; SP, de 12,2 s para 5,3 s.
- **O limite por consulta (#952).** O plugin `LimiteConsulta` faz `SET statement_timeout` antes do pedido web e `RESET` no fim.
  - **Os jobs:** os do Minion não passam pelo dispatch e seguem sem limite.
  - **O tempo esgotado:** vira 503 com JSON e `Retry-After`.
  - **A configuração:** `limite_consulta_web`, padrão 120 s; `EDUMAPS_LIMITE_CONSULTA_WEB` vale mais; 0 desliga.
  - **No LXC:** com limite de 1 s, a base de SP deu 503 e o banco ficou livre; com 120 s, a base de MT abre (17 s).

## Decisões de design

- **MV em vez de cache na aplicação.** O dado da folha só muda na carga do SIOPE, que já chama a `refresh_salario_rede()`. A MV com índice único permite o `REFRESH CONCURRENTLY`, sem tirar a tela do ar durante a carga.
- **Índice parcial amarrado ao código.** O planner só usa o índice parcial se o predicado da consulta for o mesmo do índice. Por isso:
  - o regex virou uma constante do módulo;
  - o `t/02-models/pdde_eex_indice.t` confere o predicado do índice (`pg_get_expr`) e o plano.

  Mudar um sem o outro faria a tela voltar a ler a tabela inteira, sem erro nenhum.
- **O limite por pedido, não por conexão.** Web e Minion usam o mesmo app e o mesmo `schema`. O `SET`/`RESET` no `around_dispatch` separa os dois sem precisar saber em que processo se está.
  - **Por que 120 s:** a base de análise por escola de MT levou 106 s no LXC com o banco frio. O limite pode baixar quando ela for resolvida.
  - **Por que o `before_render`:** só a exceção de tempo esgotado vira 503; as outras seguem 500.
- **Medir no produto antes do merge.** Cada uma das três PRs foi levada ao LXC antes de pedir o merge, pela regra nova do `AGENTS.md`.

## O que fica

- ~~A base de análise por escola~~: resolvida no adendo (#963).
- **As telas com login no LXC:** ainda não foram vistas.
- **A unit `edumaps-analytic` do host backend** (LX-06): quebrada e só registrada.
- **A instabilidade do `t/05-tasks/normas_busca.t` com `-j4`:** falhou uma vez em quatro rodadas.
- **O Mural (#962):** o épico com nove peças. A taxonomia da área temática, a moderação e a herança entre gestões ficam em aberto.

## Adendo: a base por escola (#963, PR #964)

Mesmo dia, depois do fechamento; o developer pediu a issue e autorizou o merge.
- **O diagnóstico.** No LXC, o resumo da base de MT levava 108 s, e 98 s deles eram de contar as escolas com folha juntando o Censo com a folha inteira. O CSV com a remuneração passava de 17 min, porque agregava a folha do país por pessoa antes de filtrar a UF.
- **A correção.** A tabela `analytics.folha_escola_ano` faz a mesma conta, por escola e ano, com as medianas do piso num array, sem CPF nem nome.
- **Na mudança de rumo**, a primeira versão era uma MV, e o `REFRESH` encheu o disco do banco do LXC, que tem 8 GB livres. A transação voltou e o banco ficou intacto.
  - Quase toda a folha é de 2025, então dividir só por ano não adiantava.
  - A tabela é preenchida aos pedaços, por ano e pelo prefixo do INEP. Cada escola cai num pedaço só.
  - A regra foi para o `AGENTS.md`.
- **No LXC:** o resumo de MT foi de 108 s para cerca de 10 s, e o CSV de MT de mais de 17 min para 5 s. O de SP sai em 8 s.
- **A equivalência no local:** 2.000 de 2.000 escolas-ano, sem nenhuma diferença.

## Estado

- **Backend:** 289 arquivos e 2.804 testes (com o adendo), PASS com `-j4` contra o banco do CI.
- **Changes:** 222 no plano (com o adendo), todas no LXC e no Docker local.
- **Ambientes:** o LXC e o Docker local rodam o `main` (41a8f3f1, com o adendo).
