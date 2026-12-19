---
titulo: "Comparar as redes municipais da UF"
publico: [comunidade]
modulo: comunidade
nivel: intermediario
status: ativo
relacionadas: [comparar-redes, rankings, fontes-e-metodologia, contexto-do-ideb]
funcionalidade: ../../funcionalidades/analise/comparar-redes-municipais.md
ultima_revisao: 2026-12-18
---

# Comparar as redes municipais da UF

> **Para quem:** conselhos, órgãos de controle, secretarias e pesquisadores
> que querem saber se uma rede gasta mais ou menos que as outras da UF, e com
> que resultado
> **Tempo de leitura:** ~4 min

## Em 30 segundos
Escolha a UF e veja as redes municipais com a folha do SIOPE na base lado a
lado: a folha por aluno, a parte do Fundeb que vai para a folha, o magistério
abaixo do piso e o IDEB da rede. Filtre pelo porte do município para comparar
redes parecidas.

## Passo a passo
1. **Onde ir:** em `/municipio/comparar-redes`, ou pelo atalho no
   [ranking de redes](rankings.md), no perfil da rede municipal ou na
   [comparação de redes do município](comparar-redes.md).
2. **O que escolher:** a UF, o ano da folha, o porte do município (opcional)
   e a etapa do IDEB do gráfico (anos iniciais ou finais).
3. **O que ver:**
   - a **cobertura**: quantas redes municipais da UF têm a folha do ano na
     base, e quantas matrículas elas somam;
   - uma frase com a **faixa da folha por aluno** (da menor à maior);
   - o **gráfico**: cada ponto é uma rede, a folha por aluno no eixo
     horizontal e o IDEB da rede no vertical, o tamanho pela matrícula. Ponto
     vazado é ano com mês estimado (pela metade ou faltando);
   - no gráfico, a **faixa sombreada** é a metade central das redes (do
     primeiro ao terceiro quartil) nos dois eixos, com as linhas da mediana.
     Só têm o nome as redes **bem fora dela** (a mais de 1,5 vez a largura da
     faixa), as de declaração parcial provável e a rede destacada;
   - a **tabela**, ordenável por qualquer coluna, com os avisos de cada rede e
     a coluna **vs. mediana do porte**; o nome do município abre a folha e o
     Fundeb da rede. Ela abre com as 20 primeiras redes na ordem escolhida;
     **Mostrar as N redes** traz o resto. A caixa **Buscar município**, o
     filtro "só essas redes" e o destaque mostram todas as que pedem. O que
     cada coluna quer dizer está em **Como ler a tabela**, logo abaixo dela;
   - fechadas, com o resumo numa linha (clique no título para abrir): as
     matrículas das redes, o repasse federal por aluno, os mínimos da
     educação e o Fundeb, e o PDDE parado nas contas das escolas;
   - a lista das redes **sem a folha na base**.

   O índice **Nesta página** (no celular, um seletor) leva a cada parte.
4. **Gastam mais e entregam menos que as semelhantes:** um quadro acima da
   tabela começa pelo resultado: quantas redes foram marcadas entre as
   avaliadas e **quais resistem a mais leituras de sensibilidade**, por nome
   (por exemplo, "Santa Terezinha e Poconé (3 de 4); nenhuma às quatro").
   Depois, **uma linha por rede marcada**: a folha por aluno, a diferença
   para a mediana do porte, o IDEB, a diferença para a mediana do porte e
   **resiste a N de M** (M são só as leituras com resultado), na ordem dessa
   conta. Clique na linha para abrir o detalhe: as escolas do IDEB, as
   edições anteriores, o INSE, se a marca depende da folha estimada, as
   quatro leituras (marcada também com a folha declarada, também entre as de
   INSE parecido, entrega menor persistente nas edições anteriores e IDEB de
   mais de uma escola; cada uma "sim", "não" ou "sem leitura"), e os links
   para a folha e o Fundeb da rede e para o que pesa no IDEB dela. Nenhuma
   leitura muda a seleção. O método fica em **Como a seleção foi feita**
   (fechado; clique para abrir).
   O quadro lista as redes com a folha por aluno acima do 3º quartil das redes
   do mesmo porte na UF e o IDEB (da etapa escolhida) abaixo do 1º quartil
   delas, só em porte com 5 redes ou mais. **Os cortes de cada porte** ficam
   numa tabela dentro do quadro: quantas redes entram na conta da folha e
   na do IDEB, o 3º quartil da folha por aluno (estimada e declarada) e o 1º
   quartil do IDEB, com centavos e duas casas quando o quartil cai entre
   duas redes; o porte com menos de 5 redes aparece como "não avaliado". Os
   quartis são por interpolação linear, sem as redes de declaração parcial
   provável. **O alcance** vem logo abaixo: quantas redes com folha foram
   avaliadas na etapa, com a parte das matrículas e da folha, e as que
   ficaram fora, por motivo (porte com menos de 5 redes, com os nomes;
   declaração parcial provável; sem IDEB da rede na etapa). Nos anos finais
   o alcance costuma ser bem menor: muitas redes municipais não oferecem
   essa etapa, e os portes grandes têm poucas redes. **O nível
   socioeconômico (INSE)** de cada rede aparece na tabela e no quadro: a
   média do INSE das escolas municipais, ponderada pelas matrículas, com
   quantas escolas têm INSE (só as que fizeram o SAEB). A rede no 1º quartil
   do INSE das redes da UF leva a marca, e uma frase diz quantas das redes
   marcadas estão nele. O INSE pesa no IDEB: uma rede que atende os alunos
   mais pobres tende a ter IDEB menor. A regra da seleção não usa o INSE,
   mas cada rede marcada diz se seria marcada **também entre as de INSE
   parecido** (o mesmo porte e a mesma metade do INSE das redes da UF, com o
   mesmo critério e o mínimo de 5 redes), e uma lista à parte mostra as
   redes que só entrariam nessa comparação. É uma leitura de
   sensibilidade, como a da folha declarada.
   **De quantas escolas vem o IDEB:** o IDEB da rede é a média das escolas
   municipais com nota na etapa, e o quadro diz quantas são ("IDEB de 6
   escolas"). Na tabela, o número vem ao lado do IDEB ("5,1 · 1 esc.").
   Quando o IDEB vem de uma escola só, a rede leva o aviso "IDEB de uma
   escola: varia muito de uma edição para outra", e uma frase no topo do
   quadro diz quantas das redes marcadas estão assim. Numa rede pequena, a
   nota de uma escola sobe ou desce bastante de uma edição para outra:
   confira as edições anteriores antes de concluir que a rede entrega menos.
   **A entrega menor se repete?** Cada rede do quadro diz como ficou o IDEB
   dela nas três edições anteriores à da seleção (hoje 2017, 2019 e 2021):
   abaixo do 1º quartil das mesmas redes do porte, acima ou no corte, sem
   nota, ou sem comparação (menos de 5 redes do porte com nota). A entrega
   menor é **persistente** quando a rede fica abaixo em todas as edições
   comparáveis, com 2 ou mais; o resumo do topo conta as marcadas
   persistentes. 2021 foi o ano da pandemia, com participação e aprovação
   atípicas. É uma leitura de persistência: a seleção não muda.
   Cada rede marcada tem o link **"O que pesa no IDEB desta rede"**, que
   abre o [contexto do IDEB](contexto-do-ideb.md) dela: o quanto o IDEB das
   escolas da rede acompanha o território, os alunos e a gestão.
   Cada rede do quadro diz se seria
   marcada **também com a folha declarada** ou **só com a estimada** (e com
   quantos meses estimados), e se a estimativa é **frágil**. No gráfico elas
   têm um anel laranja e o nome. Abaixo, **"Sairiam só pela estimativa das
   outras"** lista as redes que a folha declarada também marcaria e a
   estimada não marca: a folha delas não mudou, mas a estimativa das outras
   redes do porte subiu o corte (o 3º quartil). A frase de cada uma dá a
   folha por aluno e o corte nas duas folhas, e a linha da tabela leva o
   aviso. "Mostrar só essas redes na tabela" filtra a tabela pelas duas
   listas.
   **Baixar CSV** leva a tabela como está na tela (filtros, busca e ordem),
   com os avisos (entre eles, o das escolas municipais sem folha, quando
   passam de 20% das matrículas da rede: a comparação entre as escolas no
   painel fica distorcida), a marca, o número de escolas do IDEB em cada etapa, as edições anteriores do IDEB e a persistência da entrega menor, a quantas leituras a rede marcada resiste, o INSE da rede com a cobertura, se a rede resiste às duas leituras, o motivo de ficar fora da avaliação, os cortes do porte da rede, a dependência da estimada, as excluídas pela
   estimativa, a estimativa frágil, o
   SHA-256 da planilha do SIOPE de cada rede e as fontes.
5. **Destacar uma rede:** pelo perfil da rede ou pela comparação de redes do
   município, a página abre com a rede **destacada**: anel escuro e nome no
   gráfico, a linha marcada na tabela e uma frase com a folha por aluno contra
   a mediana do porte. "tirar o destaque" volta à UF sem marca.
6. **Como saber que deu certo:** o endereço guarda a UF, o ano, o porte, a
   etapa e a rede destacada; o link compartilhado abre o mesmo recorte.

## Entendendo os números

- **Folha por aluno:** a folha inteira declarada ao SIOPE no ano (escolas,
  Secretaria e apoio) dividida pelas matrículas da rede municipal no Censo
  Escolar. É a conta do município, não o custo de uma vaga: rede com mais
  creche custa mais por aluno.
  O painel de folha e Fundeb de cada rede mostra este mesmo número, e mais
  abaixo a conta escola a escola (a mediana das escolas, só nos meses
  completos).
- **Fundeb na folha (70%):** a parte da receita do Fundeb do ano (DCA do
  SICONFI, com a complementação da União) paga na remuneração pela parcela de
  70%, como o município declara ao SIOPE. Não é a verificação legal do
  mínimo.
- **Abaixo do piso:** a parte dos profissionais do magistério que receberam
  3 meses ou mais no ano com o salário base para 40 horas abaixo do piso no
  mês típico, com o número ao lado ("87% · 20 de 23"). A coluna ordena pela
  parte: a rede pequena com quase todos abaixo do piso vem antes da grande
  com poucos. Não é a verificação legal do piso.
- **IDEB:** a média das escolas municipais com nota na edição mais recente da
  etapa.
- **Estimada e declarada:** quando um mês veio pela metade ou falta na
  folha do SIOPE, a folha por aluno e a parte do Fundeb são **estimadas** com
  esse mês no valor de um mês típico da rede (a mediana dos meses completos,
  sem dezembro), a mesma regra do painel da rede. A estimada é a que conta:
  nas medianas, nos quartis, no gráfico e no quadro "gastam mais e entregam
  menos". A declarada aparece embaixo, menor, e as duas vão no CSV. Dezembro
  pela metade sobe só ao mês típico, sem o 13º: a estimativa é conservadora.
  Se a parte estimada do Fundeb passaria de 100% e a declarada não, vale a
  declarada: os meses estimados podem ter sido pagos por outra fonte, e o
  aviso da linha diz o valor descartado.
- **Peso da estimativa:** o quanto a folha estimada soma à declarada, em %.
  Aparece ao lado da declarada na tabela ("declarada R$ 7.661 (+18,2%)"), no
  aviso da linha e no CSV (`peso_estimativa_pct`).
- **Estimativa frágil:** a rede cuja folha estimada fica mais de 10% acima
  da declarada. Quem decide é o peso, não o número de meses estimados: um mês
  pela metade que já está perto do mês típico quase não muda a folha, e dois
  meses que faltam podem mudá-la muito. A rede frágil continua na comparação
  e no quadro, com a marca na tabela, no quadro e no painel da rede, e um
  contorno pontilhado no gráfico: confira a declarada antes de tirar
  conclusões.
- **Avisos:** "x de 12 meses por escola" diz em quantos meses a folha veio por
  escola; "estimados no mês típico" diz quais meses foram estimados; "declaração
  mudou no ano" diz que a folha não se compara à do ano anterior; "sem DCA do
  Fundeb" diz que a receita do ano não está na base.
- **vs. mediana do porte:** a folha por aluno da rede acima (+) ou abaixo
  (−) da mediana das redes do mesmo porte da UF com folha no ano, sem as de
  declaração parcial provável. A mediana é sempre da UF inteira, com ou sem o
  filtro de porte; passe o mouse para ver a mediana e quantas redes.
- **IDEB vs. mediana do porte:** o IDEB da rede na etapa escolhida menos a
  mediana das redes do mesmo porte da UF (sem as de declaração parcial).
  "Gasta mais e entrega menos" é um ponto de partida para olhar a rede, não
  uma conclusão: a parte de educação infantil, o nível socioeconômico dos
  alunos e a declaração ao SIOPE pesam, e associação não é causa.
- **Declaração parcial provável:** a rede tem poucos profissionais do
  magistério na folha para o tamanho dela: mais de 2,5 vezes a mediana de
  alunos por profissional das redes da UF (com menos de 10 redes com folha
  na UF, mais de 30). Os 12 meses podem estar lá e, mesmo assim, faltar
  gente na declaração. A rede aparece no gráfico com um anel cinza
  tracejado e o nome, tem o aviso na tabela e fica fora da frase da faixa:
  o menor gasto da UF não pode ser um erro de declaração. O critério e a
  mediana estão nas notas da tabela.
- **Fundeb fora do comum:** acima de 100% na declarada (pode ser saldo do
  ano anterior ou erro de declaração) ou abaixo de 50% (confira no painel da rede). É só
  uma nota: a rede continua na comparação, porque a parte baixa pode ser
  justamente o que se procura.

### As matrículas das redes

O bloco **As matrículas das redes** responde "quais redes da UF mais perdem
alunos?". Traz todas as redes municipais da UF, com ou sem a folha na base,
e as matrículas da primeira e da última edição do Censo Escolar (hoje 2023 e
2025), com a variação. Ao lado ficam o repasse federal por aluno e a folha
por aluno (quando a rede está no SIOPE). Assim dá para ver se quem perde
alunos recebe menos por aluno.

- A frase de cima conta quantas redes perderam e ganharam alunos e a variação
  da soma das redes. Por exemplo, em SP: "469 de 645 redes municipais perderam
  alunos de 2023 a 2025 e 175 ganharam; a soma das redes -2,4%".
- **Em que etapa a UF perde alunos.** Logo abaixo, a soma das redes por
  etapa, com a etapa que vai contra o total em destaque. Em SP: "A soma das
  redes caiu 2,4% de 2023 a 2025, mas os anos iniciais cresceram 1,4% e o
  ensino médio 1,2%; caíram a creche (−3,6%), a pré-escola (−7,9%) e os anos
  finais (−1,7%)". Uma pauta sobre "as redes que perdem alunos" tem de dizer
  que a perda está na educação infantil.
- **Etapa:** Total, Creche, Pré-escola, Anos iniciais, Anos finais e Ensino
  médio. A etapa escolhida troca as colunas, a variação, a ordenação, o
  filtro "perdeu mais de X%" e a frase de cima ("430 de 645 redes municipais
  perderam alunos na pré-escola…"). A rede sem a etapa nas duas edições
  aparece com "—"; a que abriu a etapa no período, com "abriu a etapa", nunca
  como +100%. O mínimo de 1.000 alunos continua olhando a rede inteira, não a
  etapa.
- **Perde mais alunos que crianças?** Na **creche** e na **pré-escola**, duas
  colunas a mais: **Crianças da idade**, a variação dos nascidos no município
  na idade da etapa (nascidos vivos do SINASC, na coorte de cada edição), e
  **Além da geração**, a variação da rede menos essa, em pontos. Uma frase
  dá a conta da UF: "Na pré-escola, as redes municipais de SP perdem 7,9%, e
  as crianças da idade caíram 8,1%. 45 das 398 redes com 1.000 alunos ou mais
  perdem mais de 5 pontos além da geração". O filtro **Perderam mais de 5
  pontos além da geração** mostra só essas. Uma rede que perde junto com a
  geração acompanha a natalidade; a que perde muito mais perdeu alunos para
  outras redes ou para fora da escola. O nascido é contado onde a mãe morava,
  e as crianças mudam de cidade: é a ordem de grandeza.
- **A geração que vem.** Na pré-escola, a coluna **Crianças até 2029** dá a
  variação das crianças da idade da última edição do Censo até a última cujas
  crianças já nasceram (#819). Uma frase dá a conta da UF: "Até 2029, as
  crianças da idade da pré-escola em SP caem 14,1% (já nasceram). 130 das 398
  redes com 1.000 alunos ou mais perdem 15% ou mais". O filtro **Vão perder
  15% ou mais das crianças da idade** mostra essas redes.
  - É a geração, não a matrícula prevista.
  - Na creche, a coluna diz "ainda nascendo": a coorte da creche inclui o
    ano corrente.
- **Mostrar:** todas, as que perderam, as que perderam mais de 5% ou de 10%,
  as que ganharam ou, na creche e na pré, as que perderam mais de 5 pontos
  além da geração. Por padrão, só as redes com pelo menos 1.000 alunos na
  primeira edição (a rede inteira, em qualquer etapa), porque numa rede pequena poucos alunos mudam muito o
  percentual. Desmarque para ver todas.
- Ordene por qualquer coluna. **Baixar CSV** leva a lista como está na tela.
- A tabela das redes com folha também ganha a coluna **Variação das
  matrículas**.
- A matrícula da rede municipal em cada edição usa a rede e o município da
  escola **naquela edição**. A escola que fechou conta enquanto existiu.
- Sem a edição anterior, não há variação. Com menos de 30 alunos na primeira
  edição, só a diferença em alunos.
- Perder alunos e receber menos por aluno podem aparecer juntos sem que um
  explique o outro.

### O repasse federal por aluno e a Amazônia Legal

Abaixo do quadro da folha, a seção **O repasse federal por aluno** lista
**todas** as redes municipais da UF, com ou sem a folha na base:

- **Repasse federal por aluno:** o que a União transferiu ao município no ano
  na função Educação (PNAE, PNATE, PDDE, a complementação da União ao Fundeb
  e os demais programas, pelo Portal da Transparência), dividido pelas
  matrículas da rede municipal no Censo. Não inclui a parte do Fundeb formada
  pelos impostos do estado e dos municípios, nem o salário-educação.
- **vs. mediana do porte:** acima (+) ou abaixo (−) da mediana das redes do
  mesmo porte na UF, só quando o porte tem 3 redes ou mais com repasse (com
  menos, a rede se compararia quase consigo mesma).
- **Complementação do Fundeb por aluno:** o dinheiro da União que completa o
  Fundeb das redes com menos recursos (VAAF, VAAT e VAAR). É o que mais muda
  entre as regiões.
- **Folha por aluno:** a mesma do quadro de cima; "—" onde a rede não tem a
  folha do SIOPE na base.
- **🌳 Amazônia Legal:** a marca vem da lista oficial do IBGE (edição 2024).
  Aparece também na tabela da folha. O filtro **Amazônia Legal** mostra só as
  redes de dentro ou só as de fora; no Maranhão, por exemplo, há das duas.
- **Dentro × fora da Amazônia Legal:** quando a UF tem redes dos dois lados,
  um quadro compara, porte a porte, a mediana do repasse por aluno e da
  complementação do Fundeb de dentro e de fora (com 3 redes ou mais de cada
  lado; com menos, "poucas redes"). A diferença não é causa: o porte, a
  matrícula e o valor do Fundeb da UF também pesam.
- **O denominador:** as matrículas da rede municipal no Censo, sem as creches
  e pré-escolas conveniadas. A complementação do Fundeb é distribuída pelas
  matrículas ponderadas do Fundeb, que as incluem: onde há muita creche
  conveniada, o repasse por aluno da tela sai mais alto.

**Ano do repasse** escolhe o ano (o padrão é o da folha, ou o último ano
completo); **Baixar CSV** leva esta tabela. O nome de cada rede abre a página
pública do dinheiro da educação no município.

### Os programas sem registro num ano

Na seção do repasse federal, o bloco **⚠️ Programas sem registro num ano**
lista as redes da UF com um programa contínuo (merenda, transporte, PDDE,
complementação do Fundeb) sem repasse num ano, embora o programa apareça no
ano anterior e no seguinte. É a pauta "que municípios ficaram sem a merenda
federal em 2024?" respondida na tela. O filtro **Programa** escolhe um
programa, o nome do município abre a página pública e **Baixar CSV** leva a
lista.

O arquivo da CGU não diz o motivo. A causa mais comum é a suspensão do repasse
pelo FNDE (pendência na prestação de contas ou no conselho do programa).
### O PDDE retido pela pendência da prefeitura

O bloco **PDDE retido pela pendência da prefeitura** responde "quais
prefeituras deixaram escolas municipais sem o PDDE?". Ele lista as redes da
UF com escolas que têm pendência da prefeitura (EEx/EM) na prestação de
contas do PDDE Info, na ordem do valor sem pagar. Cada linha tem o link para
a página do dinheiro do município, que mostra as escolas uma a uma.

- A frase de cima soma a UF: por exemplo, "Em AM, 3 prefeituras têm 207
  escolas municipais com pendência da prefeitura (EEx/EM) no PDDE Info:
  R$ 1.233.411 devidos e nada pago, no exercício da pendência (2025)". A
  linha de baixo dá o país inteiro, sem o filtro de porte.
- **Exercício:** a lista abre no exercício mais recente da UF; o seletor
  troca o ano. Em cada exercício, a pendência e o devido e o pago de cada
  escola são os do registro daquele ano no PDDE Info (método
  `pdde-retido-v2`), os mesmos números da página do município.
- **As que saíram da lista:** a prefeitura que regularizou a pendência sai da
  lista do exercício seguinte, mas o dinheiro do ano da pendência pode não
  ter chegado. Uma frase diz isso: "59 prefeituras com pendência da
  prefeitura em 2024 … não têm pendência em 2025; nas escolas delas,
  R$ 7.595.029 de 2024 seguem sem pagamento no dado do FNDE". O PDDE Info não
  publica o pagamento retroativo à parte: é o que o registro daquele ano
  mostra hoje. O CSV leva o exercício da tela. A
  escola com pendência da escola e da prefeitura conta aqui; a escola sem
  registro no PDDE Info fica fora.
- A pendência só da escola (UEx) é da associação da escola, não da
  prefeitura. Ela aparece à parte, na frase de baixo e numa coluna quando
  alguma rede da lista tem as duas.
- O filtro de porte vale para a lista e a frase da UF.
- O FNDE não publica o motivo de cada pagamento retido. O bloco mostra que a
  pendência e a falta de pagamento coincidem, sem afirmar que uma causou a
  outra.
- O botão **Baixar CSV** traz as mesmas colunas, com o método e o aviso.

### Os mínimos legais das redes

A seção **Os mínimos legais da educação** lista **todas** as redes municipais
da UF, com ou sem a folha na base, com o que cada uma declarou ao Tesouro
(SICONFI, RREO Anexo 14) num **exercício fechado**:

- **MDE:** o percentual aplicado em manutenção e desenvolvimento do ensino
  (mínimo de 25% das receitas de impostos);
- **Fundeb na remuneração:** a parte do Fundeb paga aos profissionais da
  educação (mínimo de 70%).

Cada número tem a marca:
- **✓ cumpre**;
- **⚠️ na margem**: até 1 ponto acima do mínimo, o que não é descumprimento;
- **✗ abaixo**;
- **não declarado**: a rede não declarou ou não está carregada, nunca 0%;
- **⚠️ fora do plausível — confira no SICONFI**: a declaração fora da faixa
  possível (MDE de 0% a 60%, Fundeb de 0% a 150%), provavelmente um erro de
  preenchimento. Ela sai das contagens de "abaixo" e "na margem", vai para o fim
  da ordenação e é contada à parte no topo.

O topo diz quantas redes declararam e quantas ficaram abaixo ou na margem.
**Só abaixo ou na margem** deixa só essas, para a seleção de uma
fiscalização. **Exercício** troca o ano. O padrão é o último exercício
fechado com cobertura, para que um ano ainda em carga, com poucas redes, não
vire o padrão. **Baixar CSV** leva a tabela com a fonte e o método
(`minimos-v4`).

É o que o ente **declarou**, não a verificação legal: vale o julgamento do
tribunal de contas.

### O Fundeb das redes

Logo abaixo dos mínimos, **O Fundeb das redes municipais** responde "quem
depende mais da União?" para **todas** as redes da UF, no mesmo exercício.
Por rede:

- **Fundeb:** a receita realizada que o município informou ao Tesouro (DCA)
  ou, sem ela, **a base dos 70% declarada** no RREO. A base declarada pode
  não incluir toda a complementação da União. A linha diz a origem.
- **Fundeb por matrícula:** pelas matrículas que o Fundeb do município paga
  (a rede municipal **e as conveniadas com o município**, como as creches
  comunitárias), no Censo Escolar mais recente. A linha diz quantas estão em
  conveniadas. É uma aproximação: a distribuição do Fundeb pondera as
  matrículas por etapa e usa o Censo do ano anterior.
- **Complementação da União** e **complementação por matrícula:** do DCA
  ou, sem ele, dos repasses da CGU. A tabela começa ordenada pela
  complementação por matrícula, que cobre todas as redes com repasse: é a
  medida da dependência que se compara entre municípios.
- **Parte da União no Fundeb:** só com o DCA. Com a base declarada fica
  "—", porque a conta poderia passar de 100%.

O topo conta quantas redes têm o DCA, quantas a base declarada e quantas
nenhum dos dois. A nota diz a precisão da base declarada no exercício, medida
onde há as duas fontes. Clique numa coluna para ordenar; **Baixar CSV** leva
a tabela com a origem, a fonte e o método (`minimos-v4`). "—" é ausência de
dado, nunca zero.

**O IDEB da rede**

- **O IDEB da rede é o mesmo que o INEP divulga?** Sim. É o IDEB oficial da
  rede municipal, que o INEP calcula com os alunos da rede e publica por
  município. Ele não é a média das escolas: nas redes de 4 a 29 escolas, as
  duas contas diferem 0,3 ponto ou mais em cerca de uma rede a cada quatro.
  Onde o INEP não divulga o IDEB da rede, a tela mostra a média das escolas
  municipais com nota, marcada com "*" (ex.: "4,9* · 3 esc."), e o CSV diz a
  origem na coluna `ideb_origem_<etapa>` (`inep` ou `media_escolas`).
**O IDEB desde a edição anterior**

- A coluna **IDEB desde a edição anterior** mostra, na etapa escolhida, a
  diferença em pontos entre o IDEB da rede na edição mais recente e na
  anterior (ex.: "+0,3"). Clique no título para ordenar: as que mais subiram
  primeiro. Acima da tabela, uma frase conta quantas redes subiram, ficaram
  iguais e caíram.
- Só há variação quando as duas edições usam a mesma conta: o oficial do INEP
  nas duas, ou a média das escolas nas duas. Se uma edição tem o oficial e a
  outra só a média, a célula mostra "—" (passe o mouse para ver o motivo).
- **De onde veio a variação.** O IDEB é a nota padronizada do SAEB (N)
  vezes o rendimento (P, que cai com a reprovação e o abandono). Quando o
  INEP divulga N e P da rede nas duas edições, abaixo da variação aparece
  "mais pela nota" ou "mais pela aprovação", e "a nota caiu" na rede que
  subiu com a nota do SAEB menor. Passe o mouse para ver a conta: quanto a
  nota e quanto o rendimento mudaram o índice. A frase acima da tabela conta,
  entre as redes que subiram, quantas subiram mais pela aprovação e quantas
  com a nota caindo. Uma alta só pela aprovação é real (menos reprovação e
  abandono), mas não diz que os alunos aprenderam mais.
- No CSV: `ideb_anterior_ano`, `ideb_anterior_<etapa>`,
  `ideb_variacao_<etapa>`, `ideb_variacao_parte_nota_<etapa>` e
  `ideb_variacao_parte_rendimento_<etapa>`.
- Em redes de poucas escolas o IDEB oscila muito entre edições: uma variação
  grande nelas pede cautela.

## Limitações conhecidas

- O quadro da folha só tem as redes com a folha do SIOPE carregada no ano; as demais não
  foram carregadas ou não têm a planilha no SIOPE (um município novo, por
  exemplo). A primeira consulta de uma UF inteira pode levar alguns segundos.
- Associação não é causa: o porte, a educação infantil e o nível
  socioeconômico pesam nos dois eixos, e os anos da folha e do IDEB diferem.

## Veja também

- [Comparar redes do município](comparar-redes.md)
- [Rankings](rankings.md)
- [Fontes e metodologia](fontes-e-metodologia.md)
- Ficha da funcionalidade: [Comparar as redes municipais da UF](../../funcionalidades/analise/comparar-redes-municipais.md)
