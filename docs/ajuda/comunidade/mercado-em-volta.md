---
titulo: "Mercado em volta da escola"
publico: [comunidade, gestor]
modulo: comunidade
nivel: basico
status: ativo
relacionadas: [painel-publico-da-escola, posicao-da-escola, base-de-analise]
funcionalidade: ../../funcionalidades/analise/mercado-em-volta.md
ultima_revisao: 2026-12-28
---

# Mercado em volta da escola

> **Para quem:** mantenedor de escola privada, gestor e quem estuda o entorno de uma escola
> **Tempo de leitura:** ~3 min

## Em 30 segundos

Para qualquer escola com coordenada no Censo Escolar, a tela diz quantas
crianças e jovens moram num raio de 500 m, 1 km ou 2 km, a renda das famílias,
quais escolas atendem ali e quais são os concorrentes privados, com o mapa.
Não precisa de login.

## Passo a passo

1. **Onde ir:** no perfil ou no painel de uma escola, **Mercado em volta →**.
2. **O que ver:** o raio (1 km de início) e três blocos: **Quem mora em
   volta**, **Quem atende no raio** e **Os concorrentes privados**.
3. **O que fazer:** trocar o raio (500 m, 1 km, 2 km); ordenar os
   concorrentes pela distância ou pelas matrículas de uma etapa; abrir o
   perfil de um concorrente pelo nome.
4. **Como saber que deu certo:** o endereço da página tem o `raio`; o link
   compartilhado abre o mesmo recorte.

## Entendendo os números

- **Quem mora em volta:** os setores do Censo Demográfico 2022 que tocam o
  raio, cada um pela parte da área dele dentro do raio (um setor metade
  dentro conta metade dos moradores). A renda é a do responsável pelo
  domicílio (média e mediana dos setores, ponderadas). Setor com poucos
  moradores tem o dado suprimido pelo IBGE: é contado como ausente, nunca
  como zero, e a tela diz quantos são.
- **A tabela por faixa:** as crianças de cada faixa ao lado das matrículas da
  etapa mais próxima no raio (de todas as redes e só das privadas). As faixas
  do Censo não batem com as idades das etapas, e os alunos atravessam o raio:
  não é uma taxa de atendimento.
- **A geração da pré-escola na cidade:** as crianças da idade da pré-escola
  (4 e 5 anos) nascidas no município da escola (ou do ponto), pelos nascidos
  vivos do SINASC, em cada edição do Censo e nas seguintes que **já
  nasceram** (marcadas com \*). Responde "a demanda da educação infantil vai
  cair na cidade?": por exemplo, "As crianças da idade da pré-escola de 2029
  já nasceram: … -13,3% sobre as da edição de 2025". É o município inteiro,
  não o raio, e a geração, não a matrícula: as famílias mudam de cidade.
- **Quem atende no raio:** as escolas em funcionamento, por rede, com as
  matrículas por etapa (Censo Escolar). A conveniada é a escola privada com
  parceria ou convênio com o poder público, como declarado ao Censo.
- **Os concorrentes privados:** cada escola privada do raio, com a distância
  em linha reta. As unidades da **mesma mantenedora** (o mesmo CNPJ da
  mantenedora declarado ao Censo) ficam à parte, fora dos concorrentes, e
  aparecem no mapa em vazado; unidades da mesma marca com outro CNPJ não
  são ligadas. O CNPJ não informado ou inválido não liga ninguém: o Censo
  traz `99999999999999` para mais de 3 mil escolas privadas, que não são uma
  mantenedora só, e elas continuam entre os concorrentes. Em **Índices do EduMaps**, a lista troca as matrículas pelos
  índices de cada concorrente (infraestrutura, formação docente, gestão e
  atendimento, de 0 a 10), com **esta escola** numa linha de referência no
  topo e ▲ acima, ▼ abaixo ou = igual a ela; dá para ordenar por qualquer
  índice. Em **Matrículas por etapa**, a coluna **Outras modalidades** (EJA,
  profissional) faz o total fechar. As privadas do município sem coordenada no Censo ficam fora
  da conta, e a tela diz quantas são.
- **Evolução das matrículas:** responde "o concorrente está ganhando ou
  perdendo alunos?". A lista mostra as matrículas da educação básica de cada
  concorrente nas três últimas edições do Censo Escolar (hoje 2023, 2024 e
  2025) e a variação da primeira à última, com ▲ (ganhou) ou ▼ (perdeu), em
  alunos e em percentual. Dá para ordenar pela variação.
  - Escola sem a edição anterior (nova, ou fora do Censo naquele ano)
    aparece como **sem a edição anterior**, nunca como +100%.
  - Com menos de 30 alunos na primeira edição, só a diferença em alunos: o
    percentual de uma base pequena engana (de 14 para 70 seria +400%).
  - **O mercado inteiro:** no fim da lista, o **total dos concorrentes** por
    edição e, se houver unidades da mesma mantenedora no raio, o **mercado
    privado do raio** (com elas). Acima da lista, uma frase responde "o
    mercado privado em volta cresce ou encolhe?", com a variação do total, e
    diz quantas escolas **entraram** no período (sem matrículas na primeira
    edição) e quantas **pararam ou fecharam**, com os alunos que tinham. As
    que fecharam ficam fora da soma; as sem coordenada no Censo não entram
    na conta.
  - **As públicas do raio:** responde "o privado cresce às custas da escola
    pública em volta?". Abaixo do mercado privado vem a linha **Públicas do
    raio**, com o total por edição e a variação. Logo abaixo, uma linha por
    rede (municipal, estadual, federal). A frase diz, por exemplo, "No mesmo
    período, as públicas do raio perderam 331 alunos (−7,4%) e o mercado
    privado ganhou 820 alunos (+5%)", com a variação de cada rede. As regras
    são as das privadas: só as escolas em funcionamento, sem esta escola, e
    as que pararam ou fecharam ficam fora da soma, contadas à parte.
  - O Censo **não segue o aluno**: a pública que perde ao lado da privada
    que ganha é uma coincidência no período, não a prova de que os alunos
    mudaram de escola. O número de crianças do raio vem do Censo 2022 e não
    tem série, então a tela não diz se o ganho veio das públicas ou de mais
    crianças.
  - **Em que etapa o raio cresce:** responde "vale abrir esta etapa aqui?".
    O quadro tem uma linha por etapa (creche, pré-escola, anos iniciais,
    anos finais e ensino médio), com as matrículas das privadas e das
    públicas na primeira e na última edição, a variação e as crianças da
    faixa de idade no raio. A frase destaca a etapa que vai contra o total,
    por exemplo: "O mercado privado do raio cresceu 5% (820 alunos) de 2023
    a 2025, mas a pré-escola privada encolheu 13,8% (156 alunos)". Lendo só
    o total, você abriria a etapa que encolhe.
  - **O seletor de etapa** (Total, Creche, Pré-escola, Anos iniciais, Anos
    finais, Ensino médio) troca a lista dos concorrentes, os totais, as
    públicas e as frases para a etapa escolhida. A escola sem a etapa
    aparece com "—". A que não tinha a etapa na primeira edição aparece como
    "sem a etapa na 1ª edição", nunca como +100%.
  - As idades do Censo 2022 só se aproximam das etapas: a creche vai de 0 a
    3 anos e a pré-escola de 4 a 5, e as duas ficam ao lado da faixa de 0 a
    4 anos. As crianças são de 2022 e não têm série.

  É a matrícula declarada ao Censo, não a captação de cada ano.

## Escolher um ponto no mapa ("vale abrir aqui?")

Para um lugar onde ainda não há escola: em **Mercado em volta → Explorar
outro ponto** (ou direto em `/mercado`), digite o município, aproxime o mapa
e clique onde pensa em abrir uma unidade. A mesma leitura aparece abaixo,
em volta do ponto. O mapa mostra os setores do Censo 2022 coloridos pela
**camada** escolhida: crianças e jovens de cada faixa por km², ou a renda
média do responsável; as 5 cores vão das menores às maiores dos setores
visíveis, e o cinza é setor sem dado. Os **pontos** são as escolas da área
que oferecem a etapa da camada (0 a 4 anos: creche e pré-escola; 5 a 9:
anos iniciais; 10 a 14: anos finais; 15 a 19: ensino médio; na renda, as
privadas), por rede, com o tamanho pelas matrículas: dá para ver onde há
muitas crianças e pouca oferta antes de clicar. Com o município escolhido e
uma faixa de idade, a tela diz **quantas crianças moram longe** de uma escola
com a etapa (a mais de 1 km e de 2 km, em linha reta, contando as escolas do
entorno do município) e destaca esses setores no mapa com um contorno
tracejado. Perto não é ter vaga: a conta mede distância, não lugar na
escola. A conta só vê as escolas com coordenada no Censo: quando alguma
escola da etapa no município não tem o ponto, a tela diz quantas ficaram
fora e o número passa a ser **no máximo** (um teto), porque a criança que
mora perto de uma delas conta como longe. Em Manaus, por exemplo, 137 das
311 escolas com creche estão sem coordenada no Censo 2025. O endereço guarda o município, a camada e a vista do mapa: o link
abre a mesma cidade. O ponto, o raio e a camada ficam no
endereço: o link compartilhado abre o mesmo lugar.

## A escola sem coordenada no Censo

Cerca de uma em cada três escolas privadas não tem a coordenada no Censo
Escolar (no Censo 2025, 13,7 mil de 42,5 mil). Sem o ponto, o EduMaps não
sabe onde ela fica, e o mercado dela não abre sozinho. A tela oferece
**Marcar no mapa onde a escola fica**: abre o mapa do município da escola;
aproxime e clique no lugar dela. A leitura é a mesma do mercado da escola:
ela não entra entre os concorrentes, e as unidades da mesma mantenedora
(pelo CNPJ declarado ao Censo) ficam à parte. Se o ponto cair em outro
município que o da escola no Censo, a tela pede para conferir. O ponto fica
só no endereço da página (dá para guardar o link): o EduMaps não grava nem
corrige o Censo.

## Limitações conhecidas

- O raio é em linha reta e ignora barreiras (rio, rodovia, linha de trem).
- Escola sem coordenada no Censo só tem a leitura pelo ponto marcado no
  mapa; as outras escolas sem coordenada não aparecem nos concorrentes nem
  no mapa (a tela diz quantas privadas do município estão nessa situação).
- O mapa de setores só aparece com o mapa aproximado (as cidades grandes
  têm dezenas de milhares de setores).

## Veja também

- [Painel público da escola](painel-publico-da-escola.md)
- [Fontes e metodologia](fontes-e-metodologia.md)
- Ficha da funcionalidade: [Mercado em volta da escola](../../funcionalidades/analise/mercado-em-volta.md)
