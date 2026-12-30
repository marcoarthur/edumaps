# Nota técnica 400: a resposta confiável do Assistente do Censo e o vídeo dele (#1095)

Ciclo de 2026-12-29, depois da nota 399. Achados AC-01, AC-02 e AC-04 da
rodada AC (P1 e P2). PRs #1097 (a correção) e #1098 (o vídeo), mergeados com
o OK do developer depois da validação visual e do CI verde. Decisões do
developer no plano: **aviso na tela** para o número sem fonte e o raciocínio
do modelo **decidido pela medição**. No meio, o developer pediu a ferramenta
pronta da escola no mesmo PR. O LXC está fora desde 25/12: validado só no
Docker local, com o modelo local (Ollama, qwen3.5:9b).

## O que foi construído

- **Ferramentas prontas no Assistente**, com a mesma fonte dos painéis:
  - `ideb`: o IDEB da escola, o oficial do INEP das redes municipal e estadual do município (#925) e a média das escolas, cada um dito, na edição mais recente com nota de cada etapa;
  - `escola`: as matrículas por etapa nas edições da série do Censo e os professores da edição mais recente, com a formação;
  - `colunas`: as colunas de uma tabela do dicionário, no lugar do `SELECT * LIMIT 1` que o prompt mandava usar.
- **`SELECT *` recusado** na `run_sql`. As 237 colunas custavam minutos de modelo, e o número errado casava com alguma outra coluna.
- **Todas as consultas** da resposta registradas e listadas na conferência ("Ver as N consultas executadas"). Antes, a tela mostrava só a última.
- **Texto vazio com resultado** vira um resumo curto do resultado. Sem ele, a tela diz que o modelo não redigiu e mostra a tabela.
- **Números sem fonte**: os números do texto que não aparecem em nenhum resultado viram um aviso amarelo.
- `EDUMAPS_CHAT_RACIOCINIO=0` desliga o raciocínio no Ollama (fica ligado).
- **Vídeo `assistente-censo`** (1 min 12 s): a diretora pergunta o IDEB e a matrícula. O aviso apareceu de verdade, num número que o modelo inventou.

## Medição (as 10 perguntas da rodada AC)

| | Certas | Vazias | Tempo |
|---|---|---|---|
| Antes (rodada AC) | 4 | 4 | 31–359 s |
| Com raciocínio, sem `escola` | 4 | 0 | 19–145 s |
| Sem raciocínio, sem `escola` | 3 | 0 | 10–68 s |
| **Com raciocínio e `escola`** | **6** | **0** | **17–148 s** |

Acertam sempre as perguntas que as ferramentas prontas cobrem. As outras, de SQL livre, acertam numa rodada e erram na outra: as crianças da creche acertaram na rodada e erraram depois, e a lista das escolas mais baixas errou sempre. O PDDE ficou para a #1096. O provedor remoto não foi medido: não mandamos pergunta a LLM externo.

## Decisões de design

- **Ferramenta pronta onde a pergunta é frequente, não um prompt maior.** Ler a tabela certa e filtrar pela escola é o que o modelo de 9B errava. A consulta pronta acerta, é pequena e cabe na checagem dos números.
- **A checagem avisa, não corrige.** Ela compara cada número do texto com os valores, as somas de coluna e, nos resultados pequenos, as diferenças entre dois valores, na tolerância do arredondamento escrito. Ficam fora o percentual, o ano, o inteiro até 10 e o código de 7 dígitos ou mais. Ela deixa passar um número errado que coincida com outra coluna de uma consulta grande: por isso as ferramentas prontas devolvem poucas colunas.
- **Raciocínio ligado.** Sem ele, as respostas saem até 5 vezes mais rápidas e acertam menos (3 contra 4, sem a `escola`). Com ele, todas couberam no limite de 300 s do backend.
- **O vídeo com uma escola real.** O Assistente lê a base do Docker local, não a de fixtures. A escola de Taubaté (35457197) está nas duas, com dados públicos; a conta da diretora é fictícia e fica só no banco de fixtures.

## Ambiente

Ao recriar o `analytic`, o `docker compose up -d` recriou o `db`. Os dois workers do Minion caíram e ficaram ~45 min parados durante a validação visual: uma pergunta do developer passou dos 300 s. Conferir os workers depois de qualquer `up -d`.

## Pendências

- **#1096** (AC-03): o PDDE da escola no Assistente.
- **AC-05**, decisão do developer: o Assistente pela conta da rede, ou a ajuda corrigida para só gestor.
- As perguntas de SQL livre seguem instáveis no modelo local. Candidatas a ferramenta pronta: as crianças da idade, as escolas da rede pelo IDEB, a folha da rede.
- **Deploy no LXC na volta (~06/01):** #1069 a #1094, e agora #1097 e #1098. `deploy_db_dev` (das #1093 e #1094) e `deploy_analytics_dev`.

## Adendo: o PDDE da escola no Assistente (#1096, PR #1099)

Mergeado no mesmo dia com o OK do developer, depois do CI verde. É o AC-03 da rodada.

- **Ferramenta pronta `pdde`:** os repasses da escola na mesma fonte do painel do PDDE (`analytics.pdde_escola_mes`). Traz o total e os meses com repasse por ano, o mês a mês e o ano aberto pela regra da #1077.
- **Sem a UEx ligada,** a ferramenta manda o modelo dizer que não sabe, e não R$ 0. É a regra da linha do tempo do PDDE.
- **Medição:** a pergunta do PDDE passou de "não disponível" a R$ 10.018,00 em 2025, em 3 repasses, em 18 s; confere com o painel. As outras ficaram como antes. A da matrícula, desta vez, não chamou a `escola`: variação do modelo local.
- **Sem demo nova:** a tela não mudou.

## Adendo: a rodada AE e o IDEB só da última edição (#1100, PR #1102)

A rodada AE fez 9 perguntas novas, numa segunda escola (Barreiras, BA). Acertaram 4 e meia, e achou-se:
- **AE-01:** o IDEB de 2009 saía como de 2025;
- **AE-02:** "2 professores sem licenciatura" quando eram zero, sem aviso.

O PR #1102 foi mergeado com o OK do developer, depois do CI verde.

- **A ferramenta `ideb` lê só a edição mais recente.** As etapas sem nota nela vêm de uma consulta à parte, com o ano da última nota e sem o número. A regra anterior, "a última nota de cada etapa", parecia generosa: dava um número a toda etapa. Mas o modelo apaga o ano, e um número velho vira um número de hoje.
- **Frases prontas em vez de JSON.** Com o JSON, o modelo de 9B trocava a etapa e a rede de linha. Com uma frase por linha, que junta quem, a rede, a etapa e o ano, acertou 5 de 5.
- **Os inteiros pequenos entram na conferência quando todas as consultas são de ferramentas prontas.** São poucas colunas, e o "2" errado não casa por acaso. Com SQL livre, eles seguem de fora: senão, "as 5 escolas" viraria aviso. A marca `pronta` vai em cada consulta.
- **Medição:** a rodada AE passou de 4 certas e meia para 7 de 9, e as 6 perguntas da escola da rodada AC acertaram as 6. As duas que seguem erradas são contagens da rede: AE-03, #1101, que depende do AC-05.

## Adendo: as contagens da rede no Assistente (#1101, PR #1103)

Mergeado com o OK do developer, depois do CI verde. É o AE-03 da rodada AE.

- **Ferramenta pronta `rede`:** os totais da rede do município (escolas, matrículas por etapa, professores), na mesma fonte do painel da rede (`analytics.mv_rede_escolas`), e as escolas da rede pelo IDEB da edição mais recente.
- **A contagem é da ferramenta, não do modelo.** Por etapa, ela já traz quantas escolas têm nota, a média simples (dita como "não é o IDEB oficial"), as 5 mais baixas, as 5 mais altas e, com `limite_ideb`, as listas com nome de quem fica abaixo e acima do valor. A primeira versão só tinha a lista de baixo, e "acima de 5" voltou com 13 (eram 5): o modelo subtraiu errado. Com as duas listas prontas, acertou.
- **Os números dentro de texto entram na conferência.** O "5,3" no nome de uma lista ou o "10 de 46" numa frase pronta agora casam com a resposta.
- **Medição (conta de escola):** "abaixo de 6" deu 10 de 46 (2 de 2); a creche da rede, 5.673 (antes 26.847); as 5 mais baixas, certas (2 de 2); Barreiras "acima de 5", 5 escolas com os nomes (2 de 2); os totais de Barreiras e os professores da rede estadual de Taubaté, certos.
- **A conta da rede segue com 403 no Assistente** até a decisão do AC-05. Se abrir, a ferramenta vale no município do vínculo.
- **Sem demo nova:** a tela não mudou.

## Adendo: a rodada AF e a escola em frases (#1104, PR #1106)

A rodada AF fez 10 perguntas novas em Ibirité (MG) e acertou 6 e meia. As de ferramenta pronta acertaram todas. Achou AF-01 (a pós-graduação: "1 professor" quando eram 30 a 31, sem aviso), AF-02 (a infraestrutura confusa no SQL livre) e AF-03 (a série da matrícula da rede, #1105). O PR #1106 foi mergeado com o OK do developer, depois do CI verde.

- **A ferramenta `escola` em frases:** a formação dos professores, as turmas e a infraestrutura. As matrículas seguem em JSON, que o modelo já lia bem.
- **A pós-graduação é uma faixa.** O Censo conta cada título, e quem tem especialização e mestrado aparece nos dois. O total vai do maior título até a soma, limitada ao número de professores. A frase diz que especialização é pós-graduação.
- **Cada contagem com o total ao lado ("de 54") e o complemento ("sem pós-graduação").** Sem eles, o modelo trocava o complemento: "5 sem pós" quando 5 era sem licenciatura. A conferência não pegava, porque o 5 existe no resultado. A defesa aqui é a frase, não o aviso.
- **As turmas de 2025 não estão na base** (decisão de 21/12). A frase diz isso e traz as de 2024 com a média de alunos por turma. Antes, o modelo dizia que o Censo não registra turmas.
- **A infraestrutura diz o que tem e o que não tem**, com rótulos. Biblioteca e sala de leitura são itens separados, e o banheiro acessível tem coluna própria.
- **Medição:** pós-graduação 5 de 5, infraestrutura 2 de 2, turmas 2 de 2. As outras perguntas da escola seguem certas, entre 9 e 48 s.
- **Sem demo nova:** a tela não mudou.

## Adendo: a série da matrícula da rede (#1105, PR #1107)

Mergeado com o OK do developer, depois do CI verde. É o AF-03, o último achado da rodada AF.

- **A ferramenta `rede` traz a série** (`clean.censo_matriculas_serie`, por município e rede): o total e as escolas com matrícula de cada edição. Entre edições seguidas, a diferença já calculada, com PERDEU/GANHOU, o percentual e o valor por etapa. As matrículas de 2025 batem com o painel da rede em todas as etapas. As escolas são as "com matrícula": a série conta 124 em Taubaté e o painel conta 127.
- **A palavra vai pronta.** Na rodada AF, o modelo errou o sinal e o valor. Com "PERDEU 459" escrito, acertou 3 de 3, e somou certo um intervalo de dois anos (Taubaté, 2023 a 2025).
- **O ordinal fica fora da conferência.** O "1ª" de uma tabela de escolas virava aviso.
- **Segue como detalhe:** o aviso em números certos que o modelo deriva por conta própria (a soma de duas etapas, "quase 2 mil").
- **Sem demo nova:** a tela não mudou.

## Adendo: a rodada AG, o SAEB e a educação especial (#1108, PR #1111)

A rodada AG fez 10 perguntas novas em Quixadá (CE), entre compostas e de temas sem ferramenta pronta. Acertou 6 e meia, e as compostas funcionaram. Achou:
- **AG-01:** as notas do SAEB fora do alcance;
- **AG-02:** a educação especial lida errada, sem aviso;
- **AG-03:** as escolas que perderam matrícula (#1109);
- **AG-04:** o aviso em soma certa (#1110).

O PR #1111 foi mergeado com o OK do developer, depois do CI verde.

- **O SAEB e a aprovação vão na frase do IDEB,** da mesma consulta e da mesma edição. A média das escolas fica sem notas.
- **A comparação da escola com a rede vem pronta, em todas as etapas da escola.** Com as linhas do IDEB soltas, o modelo comparava só uma etapa. Com a linha "ABAIXO da rede (0,5 ponto a menos)" por etapa, acertou 4 de 4.
- **O total da escola vai ao lado da educação especial e dito como total** ("108 de 689; o total da escola NÃO é o número de alunos com deficiência"). É a mesma lição da pós-graduação (#1104): o complemento e o todo escritos impedem a troca. A conferência não pegaria, porque 689, 108 e a diferença entre eles estão no resultado.
- **Sem redação, o resumo parte do texto das ferramentas prontas.** A `escola` registra cinco consultas, e o resumo de "quantos têm pós?" vinha da última, a infraestrutura.
- **Medição:** SAEB 3 de 3, educação especial 3 de 3, a composta com as duas etapas 4 de 4. **Segue instável** a parte da matrícula da pergunta composta ("caiu mais que a da rede?"): numa resposta, -284 para a rede (com aviso; são -107).
- **Sem demo nova:** a tela não mudou.

## Adendo: o aviso não marca soma certa (#1110, PR #1112)

Mergeado com o OK do developer, depois do CI verde. É o AG-04 da rodada AG.

- **Os pares ficam dentro de cada consulta.** A soma e a diferença de dois valores da mesma consulta contam como conferidas, nas consultas de até 30 valores, sem os anos. Antes, só havia a diferença, e no conjunto de todas as consultas (até 60 valores). A `escola`, com cinco consultas, passava do limite, e nem a queda 715 → 689 conferia.
- **O limite é o que segura o aviso.** Com mais valores, as somas de pares casariam com quase todo número inventado. O teste guarda os inventados das rodadas: o 26.847 (AE) e o 8.675 e o 7.361 (AF) continuam avisados.
- **Medição:** as quatro respostas com soma ou diferença (608, 2.863, 889, 26) saíram sem aviso falso.
- **Achado na medição, fora do PR:** a descrição da `escola` ("SEMPRE para perguntas de alunos") prende o modelo nela em perguntas que ela não cobre: o transporte ("o Censo não traz", são 103) e o tempo integral ("450", são 29). Proposta de issue, com o OK do developer.

## Adendo: a ferramenta escola diz o que não cobre (#1113, PR #1114)

Mergeado com o OK do developer, depois do CI verde. O defeito apareceu na medição da #1110.

- **Uma ferramenta pronta precisa dizer o seu limite.** A cada tema novo na `escola` (#1104, #1108), a descrição ficou mais forte ("SEMPRE para perguntas de alunos"). O modelo passou a parar nela em perguntas que ela não cobre: "o Censo não traz" o transporte, "450" no tempo integral (são 29).
- **O remédio é listar o que fica de fora e onde buscar:** cor/raça, transporte, tempo integral, turno, idade e sexo, por `run_sql` em `clean.censo_matriculas`, filtrado na escola. A lista vai na descrição, no fim do texto da ferramenta e no prompt.
- **Medição:** transporte 3 de 3, tempo integral 3 de 3, cor/raça 2 de 2. As perguntas das ferramentas prontas seguem certas.
- **Sem demo nova:** a tela não mudou.

## Adendo: as escolas que perderam matrícula (#1109, PR #1115)

Mergeado com o OK do developer, depois do CI verde. É o AG-03, o último achado da rodada AG.

- **A ferramenta `rede` conta escola a escola** entre as duas últimas edições: quantas perderam, ganharam e ficaram iguais, e as 5 maiores quedas e altas com o nome. A escola entra pela rede e pelo município da edição mais recente.
- **A ferramenta diz que a lista está completa.** Na primeira versão, o modelo recebeu a lista certa e refez a consulta sem o filtro da rede, o que pôs duas escolas estaduais entre as municipais. Com "NÃO refaça com run_sql, que misturaria outras redes", as cinco respostas seguintes usaram só a ferramenta.
- **As diferenças das listas entram na conferência.** A consulta escola a escola tem valores demais para os pares da #1110.
- **Medição:** Quixadá 36 de 60 (4 de 4); as maiores quedas e altas certas. **Segue instável** o cruzamento de duas listas do IDEB ("abaixo de 5 nas duas etapas"): 2 de 4.
- **Sem demo nova:** a tela não mudou.
