# Nota técnica 395: a rede estadual de cada município no ranking de redes (#1085)

Ciclo de 2026-12-27, depois da nota 394. Achado ET-01 (atrapalha; P4, P5,
P6) da rodada ET. PR #1086, mergeado com o OK do developer, depois da
validação visual. O LXC está fora desde 25/12: validado só no Docker local.

## O que foi construído

- **O ranking de redes aceita a rede de cada município**: `rede=municipal` (o padrão, como antes) ou `rede=estadual`. `%REDE_RANKING` (`EduMaps::Model::Rank::School`) dá o `tp_dependencia` do Censo e o rótulo da rede no IDEB; todas as consultas de `redes_municipais` e de `_destaque_rede` usam a rede escolhida. A resposta traz `rede` (`id`, `rotulo`, `escolas`).
- **A taxa de atendimento da educação infantil segue só municipal**: é do município (todas as redes); `rede=estadual` nela dá 400 com o motivo.
- **A tela** (`/ranking`): filtro **Rede**, aba "Redes dos municípios", nota e motivo do destaque com a rede escolhida, a rede no endereço (`rede=estadual`). No ensino médio com a municipal escolhida, uma dica aponta a estadual, com o botão que troca. O link para comparar a folha das redes municipais some com a estadual.
- **CSV:** coluna `rede`; o nome do arquivo leva "estadual".
- **Demo** `ranking-rede-estadual` (63 s), com cinco municípios fictícios da UF "ZZ" no seed.

## Medição (base local, IDEB do ensino médio 2023)

| Recorte | Redes no ranking | Fora pelo mínimo | Tempo |
|---|---|---|---|
| SP, municipal (antes) | 3 | — | 0,8 s |
| SP, estadual | 225 | 399 | 0,7 s |
| Brasil, estadual | 1.499 | 3.928 | 1,3 s |
| SP, anos finais, estadual | 216 | 282 | 0,5 s |

## Decisões de design

- **A mesma regra para as duas redes**, em vez do IDEB oficial da rede estadual (`clean.ideb_redes`). O ranking inteiro é "média simples das escolas da rede", com mínimo, variação nas mesmas escolas e INSE; trocar a fonte só para a estadual faria duas regras na mesma tela. A rodada ET mediu a diferença para o oficial na rede municipal: 0,09 ponto em média.
- **Um parâmetro, não uma rota nova.** A lógica é a mesma; a rede vira o `tp_dependencia` e o rótulo do IDEB. O padrão continua municipal: links antigos e o CSV antigo não mudam de significado.
- **A dica só no ensino médio.** É onde a rede municipal quase não existe (110 escolas contra 18,5 mil estaduais). Nos anos finais as duas redes são grandes, e o filtro basta.
- **A leitura não punitiva também aqui:** a ajuda diz que a rede estadual num município é a parte da rede do estado que fica ali; a comparação diz onde ela entrega menos, não qual governo é melhor.
- **Demo com municípios fictícios.** O banco de fixtures tem amostras de cidades reais; um ranking delas, com escolas parciais, enganaria. A demo filtra o porte de 10 a 20 mil, que só os fictícios ocupam.

## Pendências

- **Deploy no LXC na volta (~06/01):** #1069, #1070, #1073, #1074, #1076, #1078, #1080, #1083, #1084 e #1086; sem `deploy_db_dev`; depois, `refresh_contexto_ideb_redes => []`. Conferir lá o ranking estadual com o volume do produto.
- FV-02 (decisão do developer).
