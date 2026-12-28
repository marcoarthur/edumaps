---
titulo: Mercado em volta da escola
modulo: analise
status: ativo
audiencia: [investidor, gestor, pesquisador]
relacionadas: [perfil-escola, painel-escola, base-de-analise]
---

# Mercado em volta da escola

> Módulo: `analise` · Status: 🟢 ativo · Público: rede privada, gestor, pesquisador

## O que é

Uma leitura pública do entorno de qualquer escola com coordenada no Censo
Escolar, num raio de 500 m, 1 km ou 2 km: quantas crianças e jovens moram em
volta, por faixa de idade, com a renda do responsável pelo domicílio; quem
atende no raio, por rede e etapa; e os concorrentes privados, um a um, com a
distância e o mapa.

## Capacidades

- Sistema pode **estimar a demanda em volta da escola** pelos setores do Censo
  Demográfico 2022, cada um pela parte da área dele dentro do raio, com as
  crianças por faixa de idade, a população e a renda do responsável; setores
  com o dado suprimido pelo IBGE são contados como ausentes, não como zero.
- Sistema pode **mostrar a geração da pré-escola da cidade** (#807): as
  crianças da idade nascidas no município (SINASC), nas edições do Censo e
  nas seguintes que já nasceram, para dizer se a demanda da infantil vai
  cair; no mercado da escola e no do ponto livre.
- Sistema pode **mostrar a oferta no raio**: as escolas em funcionamento por
  rede (municipal, estadual, federal, privada e privada conveniada) e as
  matrículas por etapa, ao lado das crianças da faixa de idade mais próxima.
- Sistema pode **listar os concorrentes privados** no raio, com a distância,
  as matrículas por etapa, a categoria e a marca de conveniada, ordenáveis e
  no mapa, e dizer quantas privadas do município não têm coordenada; as
  unidades da mesma mantenedora (pelo CNPJ declarado ao Censo, só quando é
  um CNPJ válido) ficam à parte, fora dos concorrentes.
- Sistema pode **comparar os concorrentes com a escola** pelos índices do
  EduMaps, com a escola numa linha de referência e a marca de acima ou
  abaixo dela, ordenável por índice.
- Sistema pode **mostrar a evolução das matrículas de cada concorrente**
  (#773): as três últimas edições do Censo Escolar e a variação, ordenável,
  sem +100% para a escola nova e sem percentual de base pequena.
- Sistema pode **dizer se o mercado privado do raio cresce ou encolhe**
  (#781): o total por edição em duas linhas, a dos concorrentes e a do
  mercado privado inteiro (com as unidades da mesma mantenedora), e uma
  frase que separa o crescimento das escolas que já existiam da entrada de
  escolas novas e das que pararam ou fecharam no período. Ao lado, as
  **públicas do raio** por edição, no total e por rede, com as mesmas regras
  e o aviso de que o Censo não segue o aluno (#791).
- Sistema pode **dizer em que etapa o raio cresce** (#800): um quadro com
  as privadas e as públicas de cada etapa (creche, pré-escola, anos
  iniciais, anos finais, ensino médio) na primeira e na última edição, a
  variação e as crianças da faixa de idade do Censo 2022. Uma frase destaca
  a etapa que vai contra o total: o mercado privado pode crescer no total e
  encolher na pré-escola. Um seletor de etapa troca a lista dos
  concorrentes, os totais e as frases para a etapa escolhida.
- O raio fica no endereço: o link compartilhado abre o mesmo recorte.
- Sistema pode **ler o mercado em volta de um ponto livre do mapa** ("vale
  abrir aqui?"): o município enquadra o mapa, os setores do Censo 2022
  aparecem coloridos pela faixa de idade escolhida (por km²) ou pela renda,
  e um clique dá a mesma leitura em volta do ponto, com o ponto no endereço;
  o mapa mostra também as escolas da área que oferecem a etapa da camada,
  por rede, com o tamanho pelas matrículas; e quantas crianças da faixa moram
  a mais de 1 km e de 2 km da escola mais próxima com a etapa, com os setores
  longe destacados. O município, a camada e a vista ficam no endereço.
  As escolas da etapa sem coordenada no Censo ficam fora dessa conta: a
  tela diz quantas são e trata o número como um teto ("no máximo").
- Sistema pode **ler o mercado da escola sem coordenada no Censo** (um terço
  das privadas): o mantenedor marca no mapa do município onde a escola fica,
  e a leitura em volta do ponto tira a escola dos concorrentes e põe as
  unidades da mesma mantenedora à parte, como no mercado da escola. O ponto
  fica no endereço da página; o Censo não é alterado.

## Limites

- O raio ignora barreiras (rio, rodovia) e os alunos atravessam o raio:
  crianças e matrículas lado a lado não são uma taxa de atendimento.
- As faixas de idade do Censo não batem com as idades das etapas.
- Escola sem coordenada no Censo só tem a leitura pelo ponto marcado no mapa.
- O mapa de setores só aparece com o mapa aproximado.
