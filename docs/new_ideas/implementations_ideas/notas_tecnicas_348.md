# Nota técnica 348: a primeira semana do piloto da rede (#897, #898, #899)

Ciclo de 2026-12-15, depois da nota 347. Veio da rodada PL (`docs/personas/publicos/avaliacoes/2026-12-15-primeira-semana-piloto.md`). Pela decisão do developer de 15/12, a #897 bloqueia o início do piloto da P2. A PR #900 foi mergeada com o OK do developer.

## O que foi construído

- **A conta da escola conferida pela rede (#897):**
  - qualquer pessoa cria a conta de gestor pelo INEP. Numa escola de rede com conta de rede (um vínculo ativo bate a dependência e o município da linha mais recente no Censo), a conta precisa ser confirmada pela rede para ver a faixa do IDEB esperado e os apontes do assessor;
  - antes da confirmação, as rotas devolvem 403 com `motivo: conta_nao_confirmada`, e o resumo das 07:00 não traz os apontes;
  - a rede confirma ou recusa (`clean.gestor_confirmacoes`), ou convida a diretora pelo mesmo convite de uso único da conta de rede, e a conta nasce confirmada. Tudo fica em `clean.rede_auditoria`;
  - `/api/gestor/me` diz a situação, e o cartão da escola explica o que fazer.
- **Quem entrou (#898):**
  - `GET /api/rede/contas-escolas`: por escola, confirmada, a confirmar, convidada ou sem conta; o último acesso (`clean.gestores.ultimo_acesso_em`, gravado no login e no uso da sessão, no máximo a cada 10 minutos); quantas entraram na semana;
  - o e-mail só aparece enquanto a conta espera a decisão;
  - no assessor da rede, "a escola não tem conta confirmada" (`sem_conta`) fica à parte de "não viu".
- **O tempo numa capital (#899):**
  - o assessor da rede lê os apontes gravados e diz de quando são (`clean.assessor_leituras`, gravada a cada `atualizar`);
  - a leitura de escola nunca lida, de outra versão das regras ou de mais de um dia vai para o job `assessor_rede`, uma execução por conta. "Atualizar agora" pede o mesmo job, e a tela relê a cada 5 s até ele terminar;
  - a change `ideb_esperado_indices` traz o INSE mais recente por escola e a chave (UF, etapa, rede, ano) do IDEB;
  - o servidor web passa a `prefork` (4 workers, heartbeat de 300 s), no Docker e na unit do LXC.

## Medido (Salvador, 414 escolas, Docker local)

| | Antes | Depois |
|---|---|---|
| O assessor da rede | 9,5 s | 0,04 s (o job leu 257 escolas em ~10 s) |
| O IDEB esperado, primeira carga | 10,6 s | 0,3 s no modelo, 0,7 s na rota |
| As seções rápidas, abertas juntas | até 4,9 s na fila do morbo | menos de 0,1 s |

## Decisões

- **O bloqueio é do conteúdo, não da conta:** a conta a confirmar segue com o resto do painel (os planos, as reuniões, os contatos). A confirmação protege o que a D5 revista fechou ao público e o que o assessor diz sobre a escola.
- **Uma escola fora de rede com conta de rede não muda:** sem quem confirme, bloquear seria tirar o produto da escola.
- **A situação da escola é a melhor das contas:** confirmada, depois a confirmar, depois convidada. A conta recusada não conta.
- **O convite reaproveita o da conta de rede** (`clean.rede_convites`, `rede_convite_aceitar` passa a aceitar o papel `gestor`): o mesmo link, a mesma página, o mesmo limite por IP.
- **O job, não a requisição:** a rota da rede nunca recalcula. Na primeira abertura, ela pede o job e diz que está atualizando.
- **`prefork` em vez de `morbo`:** o `morbo` era um processo só. O `-H 300` evita derrubar o worker num pedido longo.

## Testes

- `t/04-api/rede/contas_escolas.t` (novo):
  - a situação no `/me`;
  - o 403 no assessor e no IDEB esperado, com o resto do painel em 200;
  - a escola fora de rede;
  - os totais e o e-mail só a confirmar;
  - confirmar, recusar, o escopo (escola de fora e outra rede);
  - o último acesso;
  - o convite: o link, o link novo que substitui o antigo, a senha e a conta confirmada.
- `rede/assessor.t`: a leitura gravada, o job (fila própria do teste), "atualizar agora" e o `sem_conta`.
- `rede/ideb_esperado.t`: o 403 até a confirmação.
- Vitest: `RedeContasEscolas.test.js`; o assessor da rede (a leitura e o acompanhamento até o job terminar, com timers falsos); o cartão da escola; a página do convite.
- Suítes: backend com 279 arquivos e 2.735 testes; frontend com 223 arquivos e 1.907 testes; o build passa; CI verde.
  - Uma falha intermitente de `t/05-tasks/normas_busca.t` no `-j4` local: colisão com `normas_pdde.t`, de antes deste ciclo. Sozinho e em pares, o teste passa.

## Lições

- **O Minion do host é mais velho que o do Docker** ("Active version 26 is greater than the latest version 25"): um teste que usa o Minion contra a base local quebra no host. Esses testes rodam no banco de fixtures (porta 55432).
- **O índice da chave composta não serve à busca pela segunda coluna:** `inse_pkey (nu_ano_saeb, id_escola)` era lido de trás para frente para cada escola.

## Pendências

- O LXC depois de 18/12: `deploy_db_dev` (`rede_contas_escolas`, `ideb_esperado_indices`), `deploy_backend_dev` (a unit em `prefork`), `deploy_minion_dev` e `deploy_frontend_dev`.
- O convite não sai por e-mail pela plataforma: a secretaria copia o link.
