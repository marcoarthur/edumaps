---
titulo: "O que pesa no IDEB da rede"
publico: [comunidade]
modulo: comunidade
nivel: intermediario
status: ativo
relacionadas: [comparar-redes-municipais, comparar-redes, fontes-e-metodologia]
funcionalidade: ../../funcionalidades/analise/contexto-do-ideb.md
ultima_revisao: 2026-12-12
---

# O que pesa no IDEB da rede

> **Para quem:** secretarias, conselhos, pesquisadores e jornalistas que
> querem saber se o IDEB das escolas de uma rede reflete mais o território e
> os alunos ou a gestão das escolas
> **Tempo de leitura:** ~4 min

## Em 30 segundos

Escolha a UF, o município, a rede (municipal ou estadual) e a etapa. A tela
mede, entre as escolas da rede no município, o quanto o IDEB acompanha três
grupos de forças:
- **o território em volta da escola:** renda, % de pessoas pretas,
  analfabetismo e esgoto do setor censitário;
- **os alunos:** nível socioeconômico, % de brancos na matrícula e distorção
  idade-série;
- **a gestão e a estrutura:** % de docentes com licenciatura e
  infraestrutura.

## Passo a passo

1. **Onde ir:**
   - em `/municipio/contexto-ideb`;
   - pelo cartão "O que pesa no IDEB desta rede" no perfil da rede
     municipal;
   - pelo link de cada rede marcada na
     [comparação das redes municipais](comparar-redes-municipais.md);
   - pelo cartão do município no [mapa da UF](mapa-da-uf.md), na mesma rede.
2. **O que escolher:** a UF, o município (digite o nome), a rede e a etapa.
   A rede municipal tem os anos iniciais e os finais; a rede estadual tem
   também o **ensino médio**. O endereço guarda a escolha, então dá para
   compartilhar o link.
3. **O que ver:**
   - **a frase de leitura:** o resumo da rede, por exemplo "o IDEB das
     escolas desta rede acompanha o território e o perfil dos alunos mais do
     que os fatores de gestão e estrutura medidos";
   - **o gráfico de cada grupo:** cada fator tem um ponto no coeficiente (de
     −1 a +1) e uma barra no intervalo de 95%. Quando a barra cruza o zero, a
     relação é **nula**, e o ponto fica vazado;
   - **a tabela:** o coeficiente, o intervalo, quantas escolas entraram, o
     tipo (positiva, negativa ou nula, com a força), se a direção **confirma
     a literatura** ou é **contraintuitiva**, e o ano do dado;
   - **os indicadores do INEP ainda não carregados** (regularidade e esforço
     docente, complexidade de gestão, alunos por turma, horas-aula) aparecem
     em cinza.

## Além do INSE

O território e o perfil dos alunos costumam andar juntos com o nível
socioeconômico (INSE) da escola.

- **No gráfico:** embaixo de cada fator há uma linha cinza mais fina, a
  correlação **além do INSE**, que mostra o fator com o nível
  socioeconômico controlado.
- **Quando a linha cruza o zero,** a relação **some com o INSE**: o fator
  acompanha o IDEB porque anda junto com o nível socioeconômico, não por
  conta própria.
- **Quando não cruza,** o fator **resiste ao INSE**.
- **A frase de leitura** diz o que some e o que continua. Por exemplo, em
  Taubaté a renda do setor some com o INSE, e a distorção idade-série
  continua.
- **A parcial controla só o INSE,** não os outros fatores.

## O mapa da rede

Embaixo da síntese, **O mapa da rede** mostra o território e as escolas:

- **Os setores censitários** aparecem coloridos pelo indicador que você
  escolher: renda, % de pessoas pretas, analfabetismo, esgoto ou água. Quanto
  mais escuro, maior o valor. As cinco faixas são os quintis do município. O
  setor em cinza não tem o dado, porque o IBGE suprime a informação quando
  há poucas pessoas.
- **Os distritos, subdistritos ou bairros** (nos municípios que o IBGE
  divide) são a outra opção de fundo, e a que abre primeiro. Cada área ganha
  a cor da parte das suas escolas com IDEB que estão **abaixo da média da
  rede**: quanto mais escuro, mais concentrado o problema. A área só ganha cor
  com **8 escolas com IDEB ou mais**; abaixo disso ela fica cinza, porque uma
  escola a mais mudaria muito a parte. O seletor **Divisão do IBGE** troca o
  nível; o que abre é o que tem mais áreas com cor. Cada município se divide
  de um jeito: São Paulo em 96 distritos, o Rio de Janeiro em 33 subdistritos
  e 162 bairros, Porto Alegre só em bairros.
- **Onde se concentram as escolas abaixo da média:** embaixo do mapa, a
  tabela das áreas com cor, da maior parte para a menor, com o botão para
  baixar todas as áreas em CSV.
- **As escolas da rede** ficam por cima, no **quintil do IDEB da rede**: do
  tom mais claro (o quinto mais baixo) ao mais escuro (o mais alto). A legenda
  mostra as faixas e quantas escolas há em cada uma. **As escolas sem IDEB**
  na etapa (na rede municipal, quase sempre as creches e pré-escolas) ficam
  escondidas; a caixa "Mostrar as escolas sem IDEB" as põe no mapa, em
  cinza.
- **Ao clicar numa escola**, abre um cartão com o IDEB e os indicadores do
  setor dela. O mapa também desenha a **área de influência de 1 km**, um
  círculo tracejado.
- **Municípios com mais de 5.000 setores** (as capitais grandes): o mapa
  mostra só os setores onde há escola da rede, e um aviso explica isso.
- **Para guardar o mapa como imagem**, use a captura de tela do navegador
  ou do sistema.

## Onde o IDEB perde: o aprendizado ou o fluxo

O IDEB é a nota padronizada do SAEB (N, o aprendizado, de 0 a 10) vezes o
indicador de rendimento (P, de 0 a 1, que cai com a reprovação e o
abandono). Sem reprovação nem abandono, o IDEB seria a nota: **o fluxo tira
N × (1 − P)**. O bloco mostra, na última edição com IDEB da rede:

- **quantas escolas em cada caso:** o fluxo pesa (tira 0,3 ponto ou mais), os
  dois pesam (o fluxo pesa e a nota está abaixo da mediana da rede) ou o
  aprendizado pesa (o fluxo tira menos que isso);
- **a lista das escolas**, do fluxo que mais tira ao que menos tira, com N, P
  e o IDEB, e o link para o painel de cada uma;
- **as escolas sem a nota do SAEB**, contadas à parte (não se decompõem);
- **a série da rede:** a nota padronizada, o rendimento e o IDEB **da rede**
  em cada edição, como o INEP divulga (o mesmo IDEB da comparação das
  redes). A frase diz se o IDEB da rede mudou mais pela nota ou pelo
  rendimento: a conta separa exatamente as duas partes da variação de N × P.
  Só onde o INEP não divulga a rede, a série é a da escola mediana de cada
  edição, com quantas escolas entram em cada uma, e a tela diz isso no título
  e na fonte; quando o número de escolas muda muito entre as edições
  (participação no SAEB), ela avisa que as medianas não comparam sempre as
  mesmas escolas.

O CSV leva a lista das escolas, com a versão do método
(`ideb-decomposto-v1`). Para ver as redes em que o fluxo mais tira, use
[Onde a reprovação mais tira do IDEB](ideb-fluxo-redes.md).

## As escolas nas pontas da rede

Depois do mapa, **As escolas nas pontas da rede** põe lado a lado as 4
escolas de maior e as 4 de menor IDEB da rede na etapa, como no estudo de
caso do TGI. Numa rede com menos de 8 escolas com IDEB, entra a metade de
cada lado.

- **O quadro:** as escolas ficam nas colunas e os fatores nas linhas
  (território, alunos, gestão e estrutura).
- **A última coluna** compara os dois grupos:
  - a renda pela razão entre as médias (por exemplo, "2,5 vezes");
  - os percentuais pela diferença em pontos percentuais;
  - o INSE pela diferença em pontos.
- **A frase do topo** resume as duas maiores diferenças.
- **Para levar ao conselho:** **Baixar CSV** traz o quadro com as fontes, e
  **Imprimir o quadro** imprime só o quadro, que o navegador pode salvar
  como PDF.
- **Rede com menos de 4 escolas com IDEB:** não tem quadro, e a tela diz
  por quê.

É uma descrição, não uma causa: as escolas também diferem no que a base não
mede.

## A rede entre as redes

No fim da página, **A rede entre as redes** compara a rede escolhida com as
outras redes municipais da UF que têm 15 escolas ou mais com IDEB na etapa.
Na rede estadual, a seção não compara: ela leva ao mapa da UF, que mostra o
IDEB da rede estadual em cada município.
Também dá para comparar só com as do mesmo porte (classe de população).

- **A faixa de cada fator:** cada rede é um ponto no seu coeficiente, de −1
  a +1. A rede escolhida é o ponto grande e escuro, e a mediana é a linha
  tracejada. O ponto vazado é uma relação nula.
- **A frase de cada fator** diz em quantas redes o fator anda com o IDEB na
  direção esperada e em quantas a relação é clara. Por exemplo, em SP a
  renda do setor sobe com o IDEB em cerca de 90% das redes.
- **"Esta rede"** diz a posição: maior que o coeficiente de quantas redes.
- **"Fogem do padrão"** lista as redes com a direção oposta à esperada e o
  intervalo longe do zero, cada uma com link para o contexto dela. É aí que
  vale olhar com mais cuidado.
- **A comparação é calculada de tempos em tempos** para cada UF, e a data
  aparece na tela. A UF ainda não calculada tem um aviso.

## Baixar os dados

- **Baixar CSV da síntese** (no topo da página): os fatores da rede, com o
  coeficiente, o intervalo, o tipo e o ano, mais cada item de
  infraestrutura.
- **Na [base de análise](base-de-analise.md):**
  - o bloco **Contexto do IDEB** traz o setor de cada escola e o território,
    a raça na matrícula, a distorção e o índice de infraestrutura;
  - o arquivo **Síntese do contexto do IDEB das redes** traz uma linha por
    rede, etapa e fator, para comparar cidades.
- **Para refazer a conta em R:** use o script do pacote `edumapsr`, descrito
  em Fontes e metodologia.

## Como ler a cor

Quando um fator de cor aparece na frase de leitura, a tela mostra um aviso
**"Sobre a cor"**. Os fatores de cor são a % de pessoas pretas no setor e a
% de alunos brancos na matrícula.

- **A cor mede a desigualdade do território e da matrícula,** não um
  atributo dos alunos. Ela não explica a nota de ninguém.
- **O aviso diz o que a rede mostra além do INSE:**
  - **some:** com o nível socioeconômico na conta, a relação com a cor
    desaparece, porque ela acompanha a renda e o perfil socioeconômico das
    escolas. É o caso de Taubaté e de São José dos Campos;
  - **resiste:** se continua, a relação pode refletir desigualdades que o
    INSE não mede, como segregação e acesso, e não algo dos alunos.
- **Na apresentação a um conselho,** leve o aviso junto da frase. Ele também
  vai no quadro das escolas nas pontas e nos CSVs.

## Como ler sem errar

- **"No limite":** o intervalo encosta no zero, e o tipo da relação pode
  mudar ao refazer a conta (por exemplo, no R). Cite o intervalo junto.
- **Associação não é causa.** O IDEB e um fator podem andar juntos por
  motivos que a base não mede.
- **A conta é entre escolas, não entre alunos.** Ela não descreve cada
  estudante.
- **A raça é uma medida da desigualdade do território e da matrícula**, não
  um atributo que explique a nota de alguém.
- **Redes com menos de 15 escolas com IDEB na etapa não têm a leitura:** o
  coeficiente seria instável demais.
- **Os anos são diferentes** (a última edição do IDEB, hoje a 2025; o Censo 2022; o Censo Escolar mais
  recente). Cada fator diz o seu.

## De onde vem a ideia

A tela generaliza o trabalho de Iago Epifânio, *Mapeamento multidimensional
das condições territoriais, institucionais e socioeconômicas das notas do
IDEB da rede municipal de São José dos Campos – SP* (TGI, Geografia,
FFLCH-USP, 2025). Em São José dos Campos, a tela reproduz as direções que o
trabalho encontrou. O método completo está em
[Fontes e metodologia](fontes-e-metodologia.md).
