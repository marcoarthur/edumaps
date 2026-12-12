// src/features/analises/utils/catalogo.js
// #829: os temas e as análises da página /analises. A análise nova entra numa
// linha aqui: a página, o menu ("Análises" marcado dentro dela) e os testes
// leem deste arquivo. O desenho do card fica em components/IlustracaoAnalise.svelte
// (pelo id); o tema dá a cor de fundo (`fundo`).

export const TEMAS = [
  {
    id: "mapas",
    titulo: "Mapas e território",
    fundo: "bg-rose-50",
    frase: "Onde está o problema: os municípios da UF no mapa, a rede municipal no território e o mercado em volta de um ponto.",
    analises: [
      {
        id: "mapa-uf",
        rota: "/uf/mapa",
        titulo: "O mapa da UF",
        pergunta: "Onde, no estado, a pré-escola vai perder crianças, o IDEB está mais baixo ou o PDDE ficou retido? Há uma região que se destaca?",
        publico: "Secretarias estaduais e municipais, pesquisa, imprensa",
      },
      {
        id: "contexto-ideb",
        rota: "/municipio/contexto-ideb",
        titulo: "O que pesa no IDEB da rede",
        pergunta: "O IDEB das escolas da rede acompanha o território em volta delas, o perfil dos alunos ou a gestão? O mapa da rede sobre os setores censitários.",
        publico: "Secretarias municipais, pesquisa",
      },
      {
        id: "mercado",
        rota: "/mercado",
        titulo: "O mercado em volta de um ponto",
        pergunta: "Vale abrir uma unidade aqui? As crianças, as escolas e as vagas em volta do ponto escolhido no mapa.",
        publico: "Redes privadas, secretarias",
      },
    ],
  },
  {
    id: "agrupamentos",
    titulo: "Agrupamentos",
    fundo: "bg-violet-50",
    frase: "Escolas parecidas entre si, pelos indicadores que você escolher, no mapa e com a explicação de cada grupo.",
    analises: [
      {
        id: "clusters",
        rota: "/cluster/geotag",
        titulo: "Agrupar escolas com perfil parecido",
        pergunta: "Quais escolas da região se parecem pela infraestrutura, pelos docentes, pelo IDEB ou pelo nível socioeconômico? O que distingue cada grupo?",
        publico: "Secretarias, gestores, pesquisa",
      },
    ],
  },
  {
    id: "comparacoes",
    titulo: "Comparações e rankings",
    fundo: "bg-sky-50",
    frase: "As redes e as escolas lado a lado, em tabela, com os critérios declarados e a planilha para levar.",
    analises: [
      {
        id: "comparar-redes",
        rota: "/municipio/comparar-redes",
        titulo: "Comparar as redes municipais da UF",
        pergunta: "Quanto cada rede gasta por aluno, quanto do Fundeb vai para a folha, qual o IDEB e quem perde alunos?",
        publico: "Órgãos de controle, secretarias, imprensa",
      },
      {
        id: "fluxo-redes",
        rota: "/ideb/fluxo-redes",
        titulo: "Onde a reprovação mais tira do IDEB",
        pergunta: "Em que redes municipais o IDEB perde mais pela reprovação e o abandono do que pelo aprendizado? A nota e o rendimento de cada rede.",
        publico: "Órgãos de controle, imprensa, secretarias",
      },
      {
        id: "ranking",
        rota: "/ranking",
        titulo: "Rankings",
        pergunta: "Como as escolas e os municípios se ordenam num recorte (UF, região, porte), pelos índices e pela taxa de atendimento?",
        publico: "Comunidade, secretarias, pesquisa",
      },
      {
        id: "base-analise",
        rota: "/base-analise",
        titulo: "Base de análise",
        pergunta: "Uma planilha com uma linha por escola e os indicadores que escolher, com o dicionário, para cruzar no Excel, no R ou no Python.",
        publico: "Pesquisa, terceiro setor",
      },
    ],
  },
];

/** As rotas de todas as análises (o menu "Análises" fica marcado nelas). */
export const ROTAS_ANALISES = TEMAS.flatMap((t) => t.analises.map((a) => a.rota));
