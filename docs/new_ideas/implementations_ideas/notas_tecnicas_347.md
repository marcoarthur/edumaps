# Nota técnica 347: o assessor antes do piloto da rede (#893, #894, #895)

Ciclo de 2026-12-15, depois da nota 346. Veio da rodada AE (`docs/personas/publicos/avaliacoes/2026-12-15-assessor-entregue.md`), a primeira leitura do assessor do gestor depois de pronto e a última antes do piloto da P2. A PR #896 entregou as três issues e foi mergeada com o OK do developer. Pela decisão do developer de 15/12, a adesão informada pela rede entra no piloto.

## O que foi construído

- **O cartão da escola (#893, `assessor-v8`):**
  - os apontes sem prazo seguem uma ordem fixa: primeiro a pendência no FNDE, depois o que a escola resolve (saldo, necessidades, natureza, educação especial) e, por último, os convites (registrar o PDDE, os programas);
  - o aponte de programas sem nenhum programa atendido sai do cartão (fica em "ver todos") e diz a que políticas perguntar à secretaria;
  - a pendência diz quando o PDDE Info não registra pagamento à escola no exercício.
- **As políticas da rede (#894, `elegibilidade-v3`):**
  - o arquivo curado ganha um catálogo de sete políticas, e cada critério "a rede tenha aderido a X" leva a sua política;
  - a change `rede_politicas_adesao` guarda a adesão que a rede informa, com a data. Ela é interna, sem GRANT ao leitor;
  - com a adesão, o critério passa; com "não aderiu", falha; sem nada informado, continua "depende". O Água e Campo aceita uma de três políticas;
  - `GET/PUT /api/rede/politicas` traz dois quadros. Por política: em quantas escolas a adesão decide um programa. Por programa: quantas escolas recebem, atendem, dependem só da rede, dependem de outro dado ou não atendem;
  - o componente `RedePoliticas` fica em "O dinheiro da rede".
- **O resumo por sinal (#895):** na visão da rede, cada sinal aparece com as escolas e as pendentes, e um botão "Filtrar". Os totais acompanham o filtro, e uma frase diz de quem é a pendência no FNDE (UEx ou EEx). Tudo isso também sai no CSV.

## Decisões

- **A ordem fixa não é nota:** entre os apontes com prazo, manda o prazo. A ordem fixa só desempata os sem prazo, pela consequência e por quem resolve.
- **"Fora do cartão" é "nenhum programa atendido",** e não "depende só da rede". O SRM, por exemplo, depende também do professor do AEE, e a escola também não resolve isso sozinha.
- **O quadro por política ignora a adesão já informada:** ele responde em quantas escolas aquela adesão é o critério que falta. O quadro por programa usa a adesão informada e mostra o efeito.
- **A pendência diz o fato, não a causa:** "o PDDE Info não registra pagamento à escola em 2025". Em Belém, 26 das 37 escolas com pendência estão assim.
- **Só os nomes que as normas trazem:** as políticas sem nome completo no acervo ficam pela sigla (PNEERQ, PNEEI-TEE).

## Testes

- `t/04-api/rede/politicas.t`:
  - os quadros e o escopo do vínculo;
  - as validações (política desconhecida, rede de fora, data no futuro, data com "não aderiu");
  - o efeito no aponte da escola: com a adesão, o programa "atende" e o aponte vai ao cartão; sem ela, o aponte sai do cartão.
- `elegibilidade.t`: a adesão sim e não, o "uma de três" e o catálogo.
- `assessor.t`: a ordem e a pendência sem pagamento.
- `rede/assessor.t`: o resumo por sinal e o CSV.
- Vitest: `RedePoliticas.test.js` (4 testes), o cartão e o resumo por sinal.
- Suítes: backend com 278 arquivos e 2.708 testes, com o `sqitch verify` da change nova; frontend com 222 arquivos e 1.899 testes; o build passa. CI verde.
- Docker local:
  - `sqitch` reconstruída e a change aplicada;
  - md5 do backend e o bundle conferidos;
  - a rota sem sessão devolve 401;
  - os workers seguem de pé.

## Lição

O CI compila cada módulo isolado (`perl -c`). `Politicas.pm` usava `Mojo::JSON::true` sem `use Mojo::JSON`: dentro do app, a suíte passava, porque o módulo já estava carregado. Antes do push, rodar `perl -c` em cada módulo novo.

## Pendências

- O LXC depois de 18/12: `deploy_db_dev` (a change `rede_politicas_adesao`), o backend e o frontend.
- No piloto, ver se a secretaria informa a adesão e se as escolas passam a falar com ela a partir do aponte.
