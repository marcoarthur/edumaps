# Nota técnica 338: os apontes do assessor na visão da rede (#859)

Ciclo de 2026-12-10 (noite), depois da nota 337. Um PR, feito no modo autônomo autorizado pelo developer (decisões recomendadas, merge com o CI verde), fecha a peça 5 do épico #854: o que a secretaria vê dos apontes do assessor nas escolas da rede (AS-05 e AS-06 da rodada `avaliacoes/2026-12-10-assessor-perfil.md`).

## O que foi construído

| Peça | PR | O que entrega |
|---|---|---|
| #859 | #862 (90ae2576) | **"O que o assessor apontou nas escolas"** em `/rede/dinheiro`: por escola e sinal, quantos apontes a escola ainda não viu, quantos ficaram sem resposta, viraram ação, viraram necessidade, foram dispensados (com o motivo da escola) ou se resolveram. Filtros por sinal e "só sem resposta ou não vistos", detalhe com o link da ação no plano, CSV.<br>**O aviso do prazo (AS-05):** a rede sem prazo da prestação informado no exercício é avisada de que o aviso às escolas usa o fim do exercício, com o link para informar.<br>**O "visto"** (change `assessor_visto`).<br>**O índice por escola do PDDE Info** (change `pdde_fnde_repasse_inep_idx`). |

## Decisões

- **"Não viu" é diferente de "sem resposta" (AS-06).** Sem essa distinção, a secretaria cobraria a escola por um aviso que ela nunca recebeu. O `visto_em` grava quando a escola abre o painel (o `GET` do assessor) ou recebe o resumo das 07:00. Como o desfecho, ele zera quando a parte estável dos dados muda: aponte com dado novo é aponte novo.
- **A rede só lê.** Não há ação da rede sobre o aponte: o desfecho e o motivo são da escola, e a tela diz isso. A rede vê o desfecho e o motivo da dispensa, não quem da escola respondeu; a ajuda da escola passou a dizer que a secretaria vê isso.
- **Sem nota composta.** Contagens por estado, por escola e sinal; nada de "índice de resposta" da escola.
- **As regras rodam ao abrir a seção.** O resumo chama o `atualizar` de cada escola do vínculo, como o painel faz, para que a rede não leia apontes de ontem. "Resolvido" conta só o que deixou de valer no ano corrente.
- **O índice que faltava.** Medida numa rede real do dev (Taubaté, 127 escolas municipais), a seção levava 17,5 s. O perfil de 20 escolas mostrou o tempo inteiro no `_pdde`, e dentro dele na leitura das pendências: `clean.pdde_fnde_repasse` só tinha, por escola, um índice parcial (linhas com CNPJ) e o único `(ano, codigo_inep, destinacao)`, varrido a ~60 ms por escola. Com `(codigo_inep, ano DESC)`, a seção cai para **0,9 s**, e o painel da escola também ganha.
- **Um flake antigo do R, corrigido na causa.** O CI do R falhou num teste que o PR não toca: o `local_env` do `test-config.R` restaurava as variáveis num `reg.finalizer`, que o coletor de lixo disparava num momento qualquer de outro arquivo, apagando o `EDUMAPS_LLM_PROVIDER=mock` do `test-diretrizes.R`. O escopo passou a ser o `on.exit` do `test_that`, e o teste que dependia da variável vazada declara a sua.

## Validação

- `t/04-api/rede/assessor.t` (INEPs 60859001 a 60859003): o escopo do vínculo (a escola de fora não entra, nem roda as regras), os seis estados, os totais, o aviso do prazo que some com o prazo informado, o CSV e o 401.
- `RedeAssessor.test.js` (5 testes).
- Suítes: Perl 268 arquivos / 2.525 testes; vitest 212 / 1.863; R 2.611 testes. CI verde nos quatro workflows.
- Docker local reconstruído (`sqitch`, `backend`, `minion`, `minion-analytics`, `frontend`), md5 e bundle conferidos, workers de pé.

## Pendências

- O deploy no LXC (a partir de 18/12) leva também `assessor_visto` e `pdde_fnde_repasse_inep_idx`.
- A #857 (o acervo das destinações; cada download com o OK do developer) destrava a #858. A AS-03 vem depois.
