# Nota técnica 346: o IDEB esperado com o caso e a persistência (#889, #890, #891)

Ciclo de 2026-12-14 a 15, depois da nota 345. Veio da rodada IE (`docs/personas/publicos/avaliacoes/2026-12-14-ideb-esperado.md`), a revisão da D5 pedida pela própria decisão. A rodada e a implementação foram feitas em modo autônomo, sempre com a decisão recomendada; o merge da PR #892 teve o OK do developer.

## O que foi construído

- **`ideb-esperado-v2`:** o modelo continua o da v1 (MQO do IDEB pelo INSE e por rural, por UF, etapa e tipo de rede). O que muda é o que se diz de cada escola.
- **Onde a escola perde (IE-01, #889):** cada escola leva o caso do `ideb-decomposto-v1` (aprendizado, fluxo ou os dois, com a mediana da nota da rede no município). A página da rede ganha a coluna "Onde perde" e uma frase com a contagem das escolas abaixo do esperado por caso.
- **A persistência (IE-02, #890):** a faixa é calculada também nas duas edições anteriores, cada uma com o modelo ajustado na própria edição. Cada escola leva "abaixo nas N edições", "abaixo só nesta edição" ou "abaixo em V de N". A frase conta as abaixo em todas, e a tela avisa que 2021 foi a edição da pandemia.
- **A própria escola (IE-03, #891):** `GET /api/gestor/:cod_inep/ideb-esperado`, só para o gestor da escola, e o cartão no Painel do Gestor, com a faixa, o caso e a persistência da escola e nada das outras.

## Decisões

- **A D5 revista (recomendação adotada em modo autônomo):** a página segue sem publicação; a escola vê a sua faixa; a publicação volta depois do piloto da P2. A rodada mostrou que a faixa de uma edição é ruidosa (só 32% a 46% das abaixo em 2023 já estavam abaixo em 2019; correlação do resíduo entre 0,51 e 0,62), o que pesa contra publicar uma lista.
- **O caso porque "abaixo" muda de sentido entre UFs:** na BA, 83% a 95% das abaixo perdem pelo fluxo; em SP, 14% a 31%. Sem o caso, a mesma marca pede ações diferentes.
- **O modelo de cada edição é o da v1,** com o INSE e a localização mais recentes da escola, porque o INSE não existe para todas as edições. Está dito no método.
- **A escola não vê as outras:** a resposta do gestor não traz lista nem posição; só a escola e os números do modelo. A conta de rede recebe 403 nessa rota.
- **Literatura:** Kane e Staiger (2002), sobre a volatilidade das medidas por escola, sustenta olhar mais de uma edição antes de rotular.

## Custo

A primeira carga da página da rede leva de 8 a 11 s na base local (três edições por etapa); depois vale o cache de 10 minutos, que agora inclui o ano na chave.

## Testes

- `t/04-api/rede/ideb_esperado.t`: a persistência pura; o caso e as edições na resposta da rede; a rota da escola (401 sem sessão, 403 para outra escola e para a conta de rede, 200 só com a escola).
- `IdebEsperadoEscolaCard.test.js` (3) e o teste novo de `RedeIdebEsperadoPage.test.js`.
- Suítes: backend com 277 arquivos e 2.694 testes; frontend com 221 arquivos e 1.893 testes; o build passa. CI verde.
- Docker local: md5 do backend e o bundle do frontend conferidos; a rota da escola sem sessão devolve 401; os workers seguem de pé.

## Pendências

- ~~O developer confirmar a D5 revista.~~ Confirmada em 2026-12-15.
- O LXC, depois de 18/12 (só código; não há change de banco neste ciclo).
