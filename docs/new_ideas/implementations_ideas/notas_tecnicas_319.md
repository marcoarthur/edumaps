# Nota técnica 319: o contexto do IDEB da rede (épico #689)

Sete PRs: #699, #700, #701, #702, #703, #704 e #705, que fecham as issues
#690 a #696. Ficam no backlog: #697 (onde a escola foge do esperado, fase 2)
e #698 (os indicadores docentes e de gestão do INEP; o download precisa de
permissão).

## Origem

O épico generaliza para qualquer rede municipal o trabalho de Iago Epifânio,
*Mapeamento multidimensional das condições territoriais, institucionais e
socioeconômicas das notas do IDEB da rede municipal de São José dos Campos –
SP* (TGI, Geografia, FFLCH-USP, 2025, orientação de Eduardo Girotto).

O TGI correlacionou o IDEB 2023 das escolas municipais com 15 fatores:
- o território do setor censitário: renda, valor venal, % de pretos e
  analfabetismo;
- o perfil dos alunos: raça e distorção idade-série;
- a gestão e a estrutura: formação, ICG, IED, IRD, infraestrutura, alunos
  por turma e horas-aula.

A conclusão é que o IDEB reflete mais onde a escola está e quem ela atende
do que como ela se organiza.

## Teste de viabilidade

O teste foi feito antes do épico, na base local:
- **São José dos Campos:** as direções do TGI se repetiram em renda, % de
  pretos, analfabetismo, INSE e distorção.
- **As redes de SP:** dentro de cada rede, a renda do setor sobe com o IDEB
  em 88% delas.
- **A lição:** a conta precisa ser feita dentro de cada rede. Juntar
  municípios dilui a relação.

## O que foi construído

| Issue | PR | Peça |
|---|---|---|
| #690 | #699 | **A escola no setor.** `analytics.escola_territorio` (`contexto-v1`): ponto-em-polígono só no município da escola, motivo quando a escola fica sem setor, supressão do IBGE tratada por variável. O país inteiro roda em 39 s, com 145.208 escolas com setor. |
| #691 | #700 | **A síntese.** `EduMaps::Model::ContextoIdeb` (`contexto-v2`): 9 fatores em 3 grupos; Spearman (e Pearson); intervalo de 95% por bootstrap de postos com semente fixa; tipo, força e direção esperada; frase por regra; mínimo de 15 escolas. API `/api/redes/:codigo_ibge/contexto-ideb` e `edumapsr::contexto_ideb_sintese`. |
| #692 | #701 | **A página** "O que pesa no IDEB da rede". Gráfico de intervalos e tabela por grupo, INEP a carregar em cinza, cartão no perfil da rede e link nas redes marcadas da comparação. |
| #693 | #702 | **O mapa da rede.** Setores simplificados coloridos por quintis do município; escolas pela média do IDEB da rede; círculo de 1 km. Acima de 5.000 setores, só os setores das escolas. |
| #694 | #703 | **Os extremos.** As 4 escolas de maior e as 4 de menor IDEB; a renda pela razão, os percentuais em p.p.; CSV e impressão só do quadro. |
| #695 | #704 | **A rede entre as redes.** `analytics.contexto_ideb_redes`, preenchida pela task `refresh_contexto_ideb_redes` (um job por UF); faixa de pontos por fator, a parte com o sinal esperado e as redes que fogem do padrão; filtro de porte. |
| #696 | #705 | **A base e a metodologia.** O bloco "Contexto do IDEB" na base de análise, o CSV das redes da UF, o CSV da síntese, o cartão em Fontes com a versão e o TGI, e o script R de replicação. |

## Resultados (base local, 2026-12-01)

- **São José dos Campos, anos finais (45 escolas):**
  - **território e alunos:** renda +0,63, % pretos −0,50, analfabetismo
    −0,43, INSE +0,80, % brancos na matrícula +0,62 e distorção −0,61;
  - **gestão:** licenciatura e infraestrutura saem nulas;
  - **extremos:** a renda do entorno das 4 maiores é **2,5 vezes** a das 4
    menores, como no estudo de caso do TGI.
- **SP, anos iniciais (79 redes):**
  - a renda tem o sinal esperado em 90% das redes, e o INSE em 100%;
  - a licenciatura e a infraestrutura não passam de 56%, sem relação clara.

  O padrão do TGI vale para o estado.
- **Replicação fora da plataforma:** o script R, a partir da base de
  análise, reproduz os nove ρ de São José dos Campos exatamente.

## Decisões e correções no caminho

- **Escolaridade e renda per capita:** o Censo 2022 por setor não as
  publica (#238). A recomendação inicial de "rodar a carga" estava errada e
  foi corrigida na especificação.
- **Supressão por variável:** o flag de supressão marca 88% dos setores
  ("alguma célula"). Tirar o setor inteiro deixaria quase tudo sem dado.
- **A base de análise não tinha** a raça na matrícula nem a distorção. O
  bloco novo as trouxe, e a base passou a reproduzir a síntese.
- **Bootstrap de postos com semente fixa:** a resposta se repete. O R usa
  outro gerador, e os limites podem diferir na segunda casa; os ρ são
  iguais.
- **Classes do mapa pela média sem arredondar:** com a média arredondada, a
  rede de teste dava 7 e 9 escolas em vez de 8 e 8.
- **O `Collate` do pacote R:** um arquivo novo precisa entrar no
  `DESCRIPTION`. O `test_local` não acusa a falta; só o build da imagem
  acusa.
- **Na ordem N/M da tabela de leituras** (#687) e **na faixa entre as
  redes,** a medida é sempre "N de M", sem esconder o que falta.

## Pendências

- **Backlog do épico:** #697 (onde a escola foge do esperado; começa com
  login de rede) e #698 (IRD, IED, ICG, AFD, ATU e HAD do INEP; o download
  precisa de permissão).
- **Largura de celular** da página não conferida (o redimensionamento do
  navegador automatizado não teve efeito na primeira tentativa).
- **Deploy no LXC** (fora do ar): duas changes novas, a materialização da
  #690 e o job da #695 para o país. Os itens estão no roteiro.
- **Validação com os públicos:** uma rodada da P2 (o secretário diante do
  conselho) e da P4 (replicar o TGI em outra rede).
