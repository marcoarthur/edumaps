---
titulo: "Comparar redes"
publico: [comunidade]
modulo: comunidade
nivel: basico
status: ativo
relacionadas: [buscar-escola, rankings, base-de-analise, fontes-e-metodologia]
funcionalidade: ../../funcionalidades/analise/rede-municipal.md
ultima_revisao: 2026-11-23
---

# Comparar redes

> **Para quem:** quem quer ver, num município, como as redes federal,
> estadual, municipal e privada dividem a oferta e como se saem
> **Tempo de leitura:** ~4 min

## Em 30 segundos
Escolha um município e veja, lado a lado, as redes que atendem a educação
ali: escolas, matrículas, docentes, etapas e o IDEB ao longo dos anos. Cada
rede tem um perfil analítico, que a compara com a média da mesma rede no
Brasil.

## Passo a passo
1. **Onde ir:** na busca de escolas, escolha o município e clique em
   **Comparar Redes do Município**. Também dá para chegar pelo nome do
   município no [ranking de redes](rankings.md).
2. **O que ver:**
   - a **tabela** com escolas, matrículas, docentes, etapas, alunos por
     docente e docentes com ensino superior de cada rede;
   - os gráficos de **escolas e matrículas por rede** e de matrículas por
     etapa, com a creche e a pré-escola separadas;
   - quando o município tem **escolas privadas conveniadas com a
     prefeitura**, uma nota diz quantas são e quantas matrículas em creche
     e pré-escola elas têm (somadas às da rede municipal, são o máximo da
     oferta pública); em **Ver as escolas conveniadas**, a lista delas, uma
     a uma: o bairro, se o convênio é com a prefeitura ou com a prefeitura e
     o estado, a categoria e as matrículas de creche e de pré-escola; o nome
     leva ao mercado em volta da escola, e as sem coordenada no Censo vêm
     marcadas (não aparecem em mapa nenhum). A nota e a lista contam só as
     conveniadas com creche ou pré-escola;
   - o **atendimento da educação infantil:** a taxa de atendimento da
     creche e da pré-escola (a meta 1 do PNE), em todas as redes, na rede
     municipal e, com conveniadas, na municipal somada a elas (veja
     abaixo);
   - a **linha do IDEB** por rede e etapa, de 2005 até a edição mais recente;
   - o mapa com as escolas.
3. **Perfil analítico:** acima da tabela, **Ver perfil analítico** abre uma
   rede (ou todas juntas) comparada com o Brasil, e as escolas divididas pelo
   nível socioeconômico dos alunos (INSE).

## Entendendo os números
- **Só escolas em funcionamento.** As escolas paralisadas ou extintas no
  Censo Escolar não entram: não têm aluno, e contá-las inflava o número de
  escolas e baixava os alunos por escola. É a mesma contagem do perfil, da
  lista de escolas do ranking, do ranking de redes e da
  [base de análise](base-de-analise.md). Só a linha do IDEB (abaixo) é
  outra conta: cada edição com as escolas que tiveram nota nela.
- **Matrículas e docentes** são do Censo Escolar mais recente. Quem dá aula
  em mais de uma escola conta em cada uma.
- **Taxa de atendimento da educação infantil.** Matrículas em creche
  sobre as crianças de 0 a 3 anos, e na pré-escola sobre as de 4 e 5. A
  meta do PNE é 50% na creche e 100% na pré-escola. O quadro se chama
  "Matrículas na educação infantil por criança da idade".
  - **Taxa bruta, não o indicador oficial:** a conta é uma taxa bruta de
    matrícula. Ela soma as matrículas de crianças de qualquer idade e de
    qualquer município e divide pelas crianças da idade que moram no
    município. O indicador oficial da meta 1 do PNE é outro: o percentual das
    crianças da idade que **frequentam** creche ou escola, medido em pesquisa
    domiciliar. Os números podem diferir, e por isso a tela diz "abaixo de
    50%" (pela conta bruta), e não "abaixo da meta". As vagas que faltam são
    uma estimativa pela mesma conta.
  - **Três contas:** todas as redes (a da meta, com as privadas
    inclusive), só a rede municipal, e a municipal com as privadas
    conveniadas com a prefeitura, que é um teto (o Censo marca a escola
    conveniada, não a vaga). Em Franca (SP), a rede municipal não tem
    creche, e com as conveniadas o teto fica em 48,9%.
  - **Vagas que faltam para a meta:** a meta sobre as crianças (50% na
    creche, 100% na pré-escola) menos as matrículas de todas as redes,
    arredondado para cima. É o número que vai para o plano municipal e o
    orçamento. Em Vitória de Santo Antão (PE), faltam 2.026 vagas de creche
    e 494 de pré-escola. "—" quando a meta já foi atingida. A conta usa as
    crianças do Censo 2022, e a população mudou desde então.
  - **Distrito Federal:** sem prefeitura, a conta usa a rede distrital (a
    "estadual" do Censo) e as conveniadas com o governo distrital. A
    coluna se chama "Rede do DF (distrital)".
  - **Anos diferentes:** as crianças são as do Censo Demográfico de 2022
    (IBGE), e as matrículas, do Censo Escolar mais recente.
  - **Pode passar de 100%,** com crianças de outros municípios e fora da
    idade.
  - Sem a população por idade do município, o quadro não aparece.
- **Médias simples.** "Alunos por docente" e "% docentes com superior" são
  somas da rede (todas as matrículas sobre todos os docentes). As médias do
  perfil são médias das escolas, cada escola com o mesmo peso, sem
  ponderar por matrícula.
- **Linha do IDEB.** Cada ponto é o IDEB oficial da rede no município, como o
  INEP divulga (calculado com os alunos da rede), naquela edição e etapa. Onde
  o INEP não divulga a rede, o ponto é a média das escolas com IDEB, marcada
  com "*" no tooltip. Passe o mouse no ponto para ver a origem e quantas
  escolas da rede têm IDEB.
- **Perfil analítico:**
  - **com qual Brasil:** com uma rede escolhida, a comparação é com a
    **mesma rede no país** (a rede municipal com as redes municipais do
    Brasil, por exemplo); sem filtro, com todas as redes. A linha
    "Comparada com" e o título da coluna dizem qual, com o número de escolas.
    Até 18/11/2026 a comparação era sempre com todas as redes, privadas
    inclusive: na rede municipal de Salvador, os docentes efetivos apareciam
    17,6 pontos acima do Brasil; contra as redes municipais, são 3,9;
  - **os níveis do INSE:** as escolas da rede ficam divididas pelo nível
    socioeconômico na classificação do INEP (Nível I, o mais baixo, a
    Nível VIII), com a média de cada indicador em cada nível. As faixas são
    do INEP e valem para o país todo. **Sem INSE** junta as escolas sem o
    indicador: as privadas e a maior parte das creches e pré-escolas. Até
    18/11/2026 essa seção mostrava os grupos do último agrupamento rodado na
    plataforma, que só existiam em alguns municípios;
  - a coluna **Escolas com dado** diz em quantas escolas cada média se
    apoia. O IDEB, a nota do SAEB e o INSE só existem em parte das escolas:
    as privadas não têm, e as creches e pré-escolas quase nunca;
  - o **IDEB e a nota do SAEB do perfil** vêm por etapa (anos iniciais,
    anos finais e ensino médio), cada linha comparada com o Brasil na mesma
    etapa. A escala do SAEB cresce com a série e o IDEB cai, então etapas
    diferentes não se comparam.
- **n/d ou –** = não disponível (#154). Ausência nunca é zero.

## Limitações conhecidas
- Só o Censo Escolar mais recente está carregado: matrículas e docentes não
  têm série histórica aqui. O IDEB tem.
- O mapa mostra só as escolas com coordenadas no cadastro.
- Para refazer as contas ou cruzar com outros dados, baixe a
  [base de análise](base-de-analise.md) do município.

## Privacidade
Somente dados públicos e agregados.

## Perguntas frequentes
- **Por que o número de escolas mudou?** Desde 17/11/2026, a comparação conta
  só as escolas em funcionamento. Antes contava também as paralisadas e
  extintas, cerca de 16% a mais no Brasil.
- **Por que a rede privada quase não tem IDEB?** O SAEB avalia todas as
  escolas públicas, mas só uma amostra das privadas, e o IDEB por escola
  quase não sai para elas. Quando a rede não tem nenhuma escola com nota
  numa etapa, a linha dela não aparece.
- **Por que a diferença para o Brasil mudou?** Desde 19/11/2026, uma rede
  escolhida é comparada com a mesma rede no Brasil. Antes, a média do Brasil
  juntava todas as redes; as privadas, sem docentes efetivos e com menos
  docentes licenciados, puxavam essa média para baixo.
- **Por que os grupos viraram níveis do INSE?** Os grupos antigos vinham de
  um agrupamento rodado na plataforma: mudavam quando alguém rodava outro e
  só existiam em parte dos municípios. Os níveis do INSE são públicos, do
  INEP, e iguais em todo lugar.

- **Por que as conveniadas ficam na rede privada?** O Censo classifica a
  escola pela dependência administrativa: a conveniada é privada, mesmo
  com o convênio. Para a oferta pública de creche, some as conveniadas da
  nota às matrículas da rede municipal, sabendo que a soma é um **teto**: o
  Censo marca a escola conveniada, não a vaga, e uma conveniada pode ter
  também alunos pagantes (o caso mais provável são as da categoria
  Particular; veja na [base de análise](base-de-analise.md)). Em Franca
  (SP), a rede municipal tem 0 matrícula em creche, e as 82 escolas
  conveniadas com a prefeitura têm 7.758 (78 delas oferecem creche).

## Para baixar

O link **Baixar as escolas deste município (base de análise)**, no pé da
página, abre a [base de análise](base-de-analise.md) já com o município e
os blocos de etapas, de matrículas e da parceria com o poder público: uma
linha por escola, para somar por rede (separando as conveniadas) ou
comparar com outros municípios.

## Veja também
- [Comparar as redes municipais da UF](comparar-redes-municipais.md)
- [Rankings](rankings.md)
- [Base de análise](base-de-analise.md)
- [Fontes e metodologia](fontes-e-metodologia.md)
- [Buscar escola](buscar-escola.md)
