---
titulo: O contexto do IDEB da rede
modulo: analise
status: ativo
audiencia: [gestor, pesquisador, controle, comunidade]
relacionadas: [rede-municipal, comparar-redes-municipais, base-de-analise]
---

# O contexto do IDEB da rede

> Módulo: `analise` · Status: 🟢 ativo · Público: secretaria municipal, pesquisador, órgãos de controle, comunidade

## O que é

Uma tela pública que responde, para qualquer rede municipal ou para a rede
estadual dentro de um município, "o que pesa no IDEB das escolas desta
rede?". A plataforma compara o IDEB das escolas com
três grupos de forças:
- **o território em volta de cada escola:** renda, perfil racial,
  analfabetismo e saneamento do setor censitário;
- **o perfil dos alunos:** nível socioeconômico, raça na matrícula e
  distorção idade-série;
- **a gestão e a estrutura:** formação docente e infraestrutura.

Para cada força, a tela diz se ela acompanha o IDEB, com que força, com que
incerteza e se a direção é a que os estudos esperam. Generaliza para
qualquer rede o trabalho de Iago Epifânio sobre São José dos Campos (TGI,
FFLCH-USP, 2025).

## Capacidades

- Sistema pode mostrar à secretaria, com a conta de rede, se cada escola está
  dentro, acima ou abaixo do IDEB esperado pelo nível socioeconômico dos
  alunos e pela localização, com o quanto o modelo explica e o aviso de que a
  diferença não é efeito da escola; com onde cada escola perde (aprendizado
  ou fluxo) e a faixa nas edições anteriores, para não agir sobre uma
  edição só. A própria escola vê a sua faixa no Painel do Gestor, e nada
  das outras (#889 a #891).
- Sistema pode separar, escola a escola, onde o IDEB da rede perde: no
  aprendizado (a nota do SAEB) ou no fluxo (a reprovação e o abandono), com a
  série da rede que diz se o IDEB mudou por ensinar mais ou por aprovar mais
  (com a nota e o rendimento oficiais da rede, do INEP; a escola mediana só
  onde o INEP não divulga a rede).
- Sistema pode ordenar as redes municipais da UF ou do país pelo quanto a
  reprovação e o abandono tiram do IDEB, com a nota e o rendimento de cada
  uma.
- Sistema pode **ligar cada escola ao setor censitário onde ela está** e
  trazer os indicadores do território. A escola sem coordenada, ou com a
  coordenada fora do município, fica sem setor, com o motivo.
- Sistema pode **medir, dentro de cada rede e etapa, quanto o IDEB acompanha
  cada força**:
  - com a incerteza;
  - com a classificação em positiva, negativa ou nula;
  - dizendo se a direção confirma a literatura;
  - com o ano de cada dado.
- Sistema pode **mostrar onde se concentram as escolas abaixo da média da
  rede** nos distritos, subdistritos ou bairros do IBGE, com o mínimo de 8
  escolas com IDEB para a área ganhar cor, e o IDEB de cada escola nos
  quintis da rede (#827).
- Sistema pode **fazer a mesma leitura para a rede estadual no município**,
  com o ensino médio como etapa, para a Secretaria Estadual ver o
  território das escolas dela. A comparação entre as redes continua a das
  redes municipais (#826).
- Sistema pode **separar o que pesa além do nível socioeconômico dos
  alunos**: cada fator traz a correlação controlando o INSE da escola, e a
  frase diz o que resiste ao INSE e o que some com ele.
- Sistema pode **resumir a rede numa frase de leitura**, por exemplo "o IDEB
  acompanha o território e o perfil dos alunos mais do que os fatores de
  gestão e estrutura medidos". Sempre avisa que associação não é causa e que
  a conta é entre escolas, não entre alunos.
- Sistema pode **recusar a leitura de redes pequenas demais**, com menos de
  15 escolas com IDEB na etapa.
- Sistema pode **mostrar a rede no mapa do território**:
  - os setores censitários do município coloridos por um indicador, em
    quintis;
  - as escolas da rede marcadas pela média do IDEB da rede;
  - a área de influência de 1 km da escola escolhida.
  - Nas capitais grandes, o mapa mostra só os setores com escola.
- Sistema pode **pôr lado a lado as escolas nas pontas da rede**: as 4 de
  maior e as 4 de menor IDEB, com os fatores de cada uma, a comparação dos
  grupos e a exportação em CSV e para impressão.
- Sistema pode **comparar a rede com as outras redes da UF** (todas ou só as
  do mesmo porte), fator a fator. Mostra:
  - a posição da rede;
  - a mediana;
  - em quantas redes o fator anda com o IDEB na direção esperada;
  - as redes que fogem do padrão.
- Sistema pode **mostrar o resumo no perfil da rede** e levar das redes
  marcadas na comparação de redes ao contexto do IDEB delas.
- Sistema pode **entregar a mesma síntese por API, em CSV (da rede e de
  todas as redes da UF) e na base de análise por escola**, e refazê-la no R
  com o script do pacote. É a conta que a pesquisa reproduz, com versão
  citável em Fontes e metodologia.

## Planejado (épico #689, backlog)

- Os indicadores docentes e de gestão do INEP: regularidade, esforço,
  complexidade, alunos por turma e horas-aula (#698).
- Onde a escola foge do esperado pelo contexto (#697).

## Limites

- **Anos diferentes:** a tela usa a última edição do IDEB (hoje a 2025), o Censo 2022 e o Censo Escolar
  mais recente, e cada fator diz o seu ano.
- **Dados que o Censo 2022 não publica por setor:** escolaridade e renda per
  capita.
- **Não é efeito da escola:** a tela mostra associação, não causa.
