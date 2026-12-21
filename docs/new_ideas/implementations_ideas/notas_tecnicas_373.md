# Nota técnica 373: os pedidos da rede à escola (#1031)

Ciclo de 2026-12-21, depois da nota 372. É a terceira issue do ciclo da
gestão (rodada OP, OP-05). As perguntas são "o que a rede me pediu, e até
quando?" (P1) e "quais escolas não entregaram o que pedi?" (P2). O plano está
em [`docs/design/2026-12-21-pedidos-da-rede.md`](../../design/2026-12-21-pedidos-da-rede.md).
PR #1036, mergeado com o OK do developer.

**Decisões do developer (21/12):**
- só a conta confirmada pela rede (#897) vê e responde;
- sem e-mail: o pedido aparece só no painel e no calendário;
- dois tipos de pedido: um documento ou uma confirmação. A ação no plano fica de fora.

## O que foi construído

- **As tabelas** (change `rede_pedidos`):
  - `clean.rede_pedidos`: a rede, o título, o motivo, o tipo, o prazo e o prazo original, e o cancelamento;
  - `clean.rede_pedidos_escolas`: uma linha por escola pedida, com a resposta, o documento (a versão é guardada) e quem respondeu.

  Nenhuma das duas tem GRANT ao `edumaps_leitor`: estão em `%SENSIVEIS` e o verify falha se o leitor conseguir ler.
- **`EduMaps::Model::PedidosRede`:**
  - criar, mudar o prazo, cancelar e responder;
  - as visões da rede, da escola e do conselho;
  - a situação pura de cada escola num pedido: respondido, respondido com atraso, atrasado ou pendente.
- **As rotas:**
  - a rede, em `/api/rede/pedidos`: a lista, criar, o prazo, cancelar, o documento anexado e os totais do conselho;
  - a escola, em `/api/gestor/:inep/pedidos`: a lista e responder.
- **As telas:**
  - `/gestor/pedidos` e `/rede/pedidos`;
  - o aviso na frase do alto do painel da escola;
  - o grupo "Pedidos da rede" no calendário;
  - "Os pedidos às escolas" no documento para o conselho.

## Decisões de design

- **O motivo é obrigatório e o prazo original fica registrado.** É o cuidado da P1: o pedido não pode virar uma caixa de cobrança.
- **A conta não confirmada vê só a contagem.** A página e o painel dizem quantos pedidos há e pedem a confirmação; o conteúdo e o calendário ficam fechados, como nos apontes do assessor. Para a rede, a escola aparece "sem conta confirmada".
- **A resposta aponta para um documento da escola.** O documento já está em Documentos, ou é um arquivo novo que entra lá. A rede baixa só o documento anexado e só pela rota do pedido; os outros documentos da escola continuam fechados para ela.
- **A escola pedida é filtrada pelo município e pela dependência.** Uma conta com a rede estadual e a municipal do mesmo município pediria às escolas das duas (achado durante o ciclo).
- **O conselho vê só os totais do ano** (condição da P5): pedidos, escolas pedidas e o estado das respostas. Nunca os títulos, os motivos ou as respostas.
- **O pedido cancelado sai da lista da escola.** Responder a ele devolve 409 ("A rede cancelou este pedido"), não 404.

## O que se aprendeu

- **O `run.sh` da auditoria esconde o erro do seed** (`2> /dev/null`) e sai com 255 sem mensagem. Para ver o erro, rodar o `e2e_demo.pl seed` à mão contra o banco de fixtures.
- **Em Svelte, `{/if}` colado no texto come o espaço.** "prazo 18/12/2026(venceu": a frase foi montada numa expressão só.

## Números

- **Testes:**
  - `pedidos_rede.t`: 9 subtestes;
  - os testes relacionados (calendário, conferência do Censo, `leitor_grants`, `inep_teste_unico`): 211 verificações ao todo;
  - vitest: 247 arquivos e 2.049 testes.

  O CI passou de primeira.
- **Auditoria das telas de conta:** 24/24.
  - `gestor-pedidos`: 1 tela no computador e 1,1 no celular (teto 1,5 e 2,5);
  - `rede-pedidos`: 1,3 e 1,5 (mesmos tetos).

## Pendências

- **O aviso fora do EduMaps** (e-mail ou WhatsApp, #1032, que a rede paga).
- **A ação no plano como tipo de pedido.**
