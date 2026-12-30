---
titulo: Comparar as redes municipais da UF
modulo: analise
status: ativo
audiencia: [controle, gestor, pesquisador, comunidade]
relacionadas: [rede-municipal, financeiro, folha-pagamento, ranking]
---

# Comparar as redes municipais da UF

> Módulo: `analise` · Status: 🟢 ativo · Público: órgãos de controle, secretaria municipal, pesquisador, comunidade

## O que é

Uma tela pública que põe lado a lado as redes municipais de uma UF que têm a
folha do SIOPE na base: quanto cada uma gasta com a folha por aluno, quanto
da receita do Fundeb vai para a folha, quantos profissionais do magistério
ficam abaixo do piso e qual o IDEB da rede. Responde "esta rede gasta mais ou
menos que as parecidas, e com que resultado?" sem montar planilha.

## Capacidades

- Sistema pode **comparar as redes municipais de uma UF num ano da folha**,
  com filtro pelo porte do município (classes de população do IBGE).
- Sistema pode **mostrar as redes que gastam mais e entregam menos numa linha
  cada** (#1013), com a folha por aluno, o IDEB, as diferenças para o porte e
  a quantas leituras de sensibilidade a rede resiste; a linha abre para o
  detalhe. A tabela de todas as redes abre com as 20 primeiras na ordem
  escolhida, e o resto da comparação (matrículas, repasse, mínimos, PDDE
  parado) fica em seções fechadas com o resumo numa linha.
- Sistema pode **calcular a folha por aluno de cada rede**: a folha inteira
  declarada ao SIOPE no ano (escolas, Secretaria e apoio) dividida pelas
  matrículas da rede municipal no Censo Escolar.
- Sistema pode **mostrar a parte da receita do Fundeb paga na folha** pela
  parcela de 70%, com a receita do ano do DCA (SICONFI), e o magistério
  abaixo do piso de cada rede.
- Sistema pode **cruzar a folha por aluno com o IDEB da rede** (anos iniciais
  ou finais) num gráfico de dispersão, com o tamanho pela matrícula; cada
  rede abre o painel de folha e Fundeb dela.
- Sistema pode **estimar a folha do ano** com os meses pela metade ou que
  faltam no valor de um mês típico da rede (a regra do painel da rede), e
  usar a estimada nas medianas, nos quartis, no gráfico e na seleção, com a
  declarada ao lado.
- Sistema pode **publicar os cortes do critério** de cada porte (as redes na
  conta, o 3º quartil da folha e o 1º quartil do IDEB), na tela e no CSV,
  para que outra pessoa refaça a seleção, e **dizer o alcance**: as redes
  avaliadas na etapa (com a parte das matrículas e da folha) e as que
  ficaram fora, por motivo.
- Sistema pode **dizer o quanto a seleção depende da estimativa**: se a
  rede seria marcada também com a folha declarada ou só com a estimada, e
  dizer o peso da estimativa (o quanto a estimada soma à declarada), marcando
  como frágil a que soma mais de 10%, aqui e no painel da rede; e mostrar à
  parte as redes que a declarada marcaria e a estimativa das outras tirou
  (o corte do porte nas duas folhas); o CSV leva o
  SHA-256 da planilha de cada rede, para a trilha de evidência.
- Sistema pode **mostrar o nível socioeconômico (INSE) de cada rede**, com
  a cobertura e a marca do 1º quartil da UF, e dizer quantas das redes
  selecionadas estão nele; e **dizer se a seleção resiste à comparação com
  redes de INSE parecido** (o mesmo porte e a mesma metade do INSE), com as
  redes que só entrariam nela.
- Sistema pode **mostrar o IDEB oficial de cada rede**, o que o INEP divulga
  por município (calculado com os alunos da rede), e não a média das escolas;
  onde o INEP não divulga a rede, a média das escolas entra marcada com "*",
  e o CSV diz a origem de cada número.
- Sistema pode **mostrar quanto o IDEB de cada rede mudou desde a edição
  anterior** (na etapa escolhida), ordenar as redes por essa variação e dizer
  quantas redes da UF subiram, ficaram iguais e caíram; só compara a mesma
  conta nas duas edições (o oficial com o oficial). Também no CSV.
- Sistema pode **dizer se a variação do IDEB da rede veio da nota do SAEB
  ou da aprovação**, rede a rede, e contar na UF quantas redes subiram mais
  pela aprovação e quantas subiram com a nota caindo, com a nota padronizada
  e o rendimento oficiais das duas edições. Também no CSV.
- Sistema pode **dizer de quantas escolas vem o IDEB de cada rede**, no
  quadro, na tabela e no CSV, e avisar quando ele vem de uma escola só (varia
  muito de uma edição para outra), contando as redes selecionadas nessa
  situação.
- Sistema pode **dizer se a entrega menor de cada rede se repete** nas
  edições anteriores do IDEB, contra as mesmas redes do porte, e contar no
  resumo as redes selecionadas em que ela é persistente.
- Sistema pode **pôr lado a lado as leituras de sensibilidade** de cada rede
  selecionada (folha declarada, INSE parecido, edições anteriores e IDEB de
  mais de uma escola), contar a quantas ela resiste e resumir quais resistem
  a mais leituras.
- Sistema pode **listar os mínimos legais declarados de todas as redes
  municipais da UF** (#770): o MDE e o Fundeb na remuneração de um exercício
  fechado, com a marca cumpre, na margem, abaixo ou não declarado, a
  contagem no topo, o filtro "só abaixo ou na margem" e o CSV, sem abrir
  município a município. É o declarado ao Tesouro, não a auditoria. A
  declaração fora do plausível (por exemplo, um MDE de milhões por cento) é
  marcada para conferência e não entra nas contagens (#778, `minimos-v3`).
- Sistema pode **comparar o Fundeb de todas as redes municipais da UF** no
  exercício: o Fundeb (a receita do DCA ou a base dos 70% declarada, com a
  origem), por matrícula, a complementação da União e por matrícula, e a parte
  da União no Fundeb onde há a receita, com a precisão da base declarada e o
  CSV.
- Sistema pode **dizer quais escolas municipais ficaram sem folha
  declarada** no painel da rede e avisar, na comparação e no painel, quando
  elas passam de 20% das matrículas (a comparação entre as escolas fica
  distorcida).
- Sistema pode **avisar o que atrapalha a comparação**: mês faltando ou pela
  metade (folha por aluno abaixo da real), declaração que mudou no ano, rede
  sem DCA do Fundeb, parte do Fundeb fora do comum (acima de 100% ou abaixo
  de 50%); **marcar a declaração parcial provável** (poucos profissionais do
  magistério para o tamanho da rede, contra a mediana da UF), fora da frase
  da faixa e com marca própria no gráfico; e **dizer a cobertura**: quantas redes da UF (e quantas
  matrículas) têm a folha carregada, com a lista das que faltam.
- Sistema pode **mostrar o padrão e quem foge dele**: a faixa central
  (do primeiro ao terceiro quartil) e as medianas no gráfico, com o nome só
  das redes bem fora da faixa; a folha por aluno de cada rede contra a
  mediana das redes do mesmo porte da UF; buscar um município na tabela e
  abrir a página com uma rede destacada.
- Sistema pode **apontar quem gasta mais e entrega menos que as
  semelhantes** (folha por aluno acima do 3º quartil do porte e IDEB abaixo
  do 1º quartil, na etapa escolhida), num quadro com o critério, no gráfico
  e num filtro da tabela, com o IDEB de cada rede contra a mediana do porte;
  e **baixar a tabela** como está na tela (CSV, com os avisos e as fontes).
- Sistema pode **mostrar quais redes municipais da UF mais perdem alunos**
  (#790): as matrículas de cada rede na primeira e na última edição do Censo,
  com a variação, o repasse federal e a folha por aluno ao lado; filtro
  "perdeu mais de X%" e o mínimo de alunos; a variação também na tabela das
  redes com folha; CSV como está na tela. **Por etapa** (#799): um seletor
  (creche, pré-escola, anos iniciais, anos finais, ensino médio) troca as
  colunas, o filtro e a frase; a soma da UF por etapa destaca a etapa que vai
  contra o total; o CSV traz todas as etapas. **Com a geração** (#808): na
  creche e na pré-escola, a variação das crianças da idade do município
  (SINASC) e a diferença em pontos ao lado de cada rede, o filtro "perdeu
  mais de 5 pontos além da geração" e a frase da UF com a contagem. **A
  geração que vem** (#819): na pré, a variação das crianças da idade até a
  última edição já nascida (2029), ordenável, com o filtro "vão perder 15% ou
  mais" e a frase da UF; a mesma fonte do Assistente
  (`analytics.mv_criancas_idade`).
- Sistema pode **listar as prefeituras da UF que deixaram escolas sem o
  PDDE por pendência delas** (#797): as redes com escolas municipais com
  pendência da prefeitura (EEx/EM) no PDDE Info, com o PDDE devido, o pago e
  o sem pagar no exercício escolhido (a mesma regra da página do
  município; #810, `pdde-retido-v2`: um seletor de exercício e as
  prefeituras do exercício anterior que saíram da lista com o atrasado sem
  pagamento), na ordem do valor sem pagar, com a linha do país, a pendência
  só da escola (UEx) à parte, o aviso de que a coincidência não prova a
  causa e o CSV.
- Sistema pode **comparar o repasse federal por aluno de todas as redes
  municipais da UF** (com ou sem folha): o total que a União repassou na
  função Educação e, dentro dele, a complementação da União ao Fundeb, contra
  a mediana das redes do mesmo porte, com a folha por aluno ao lado quando
  houver (#723).
- Sistema pode **listar as redes com um programa contínuo sem registro num
  ano** (#772): merenda, transporte, PDDE ou complementação do Fundeb sem
  repasse entre dois anos com registro, por programa, com o link para a
  página pública, o texto da causa provável e o CSV.
- Sistema pode **contar o indício de acúmulo na folha de cada rede**: quantos
  profissionais têm a carga somada acima de 60 h ou estão na folha de outro
  município no mesmo mês, contando cada pessoa uma vez (o SIOPE repete a
  pessoa em linhas por fonte), com o aviso de que é indício e não
  irregularidade. Só as contagens; os nomes ficam na conta da própria rede
  (#1117).
- Sistema pode **mostrar os efetivos na folha de cada rede**: a parte do
  magistério e a dos não docentes com vínculo efetivo, ao lado da referência
  do PNE (90% e 50%, estratégia 18.1), no mês de referência de cada rede, com
  CSV. É referência, não veredito: a folha é a declarada ao SIOPE, e a rede
  que declarou a maior parte da folha sem vínculo fica marcada e fora dos
  totais (#1121).
- Sistema pode **marcar os municípios da Amazônia Legal** pela lista oficial
  do IBGE e filtrar as redes de dentro ou de fora dela.
- A UF, o ano, o porte, a etapa e a rede destacada ficam no endereço: o link compartilhado abre
  o mesmo recorte. Há atalhos no ranking de redes, no perfil da rede e na
  comparação de redes do município.

## Limites

- A folha por aluno é a conta do município, não o custo de uma vaga: rede
  com mais creche custa mais por aluno, e a folha inclui quem não está em
  sala.
- A parte do Fundeb e o piso não são as verificações legais (despesa
  liquidada, base da lei, gratificações).
- Associação não é causa: porte, educação infantil e nível socioeconômico
  pesam nos dois eixos do gráfico, e os anos da folha e do IDEB diferem.
- Só entram as redes com a folha do SIOPE carregada no ano.
