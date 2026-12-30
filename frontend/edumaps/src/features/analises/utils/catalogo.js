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

// #1126 (rodada BA, BA-01): as perguntas que as análises respondem, uma por
// seção, para a busca de /analises. A seção nova de uma análise entra aqui com
// a pergunta e as palavras que as pessoas usam; `secao` é o id da <Secao> na
// página (o link abre a seção recolhida, D-BA-2). Catálogo curado, sem índice
// de texto nem LLM (D-BA-1). O teste confere que cada `secao` existe.
export const PERGUNTAS = [
  ...TEMAS.flatMap((t) => t.analises.map((a) => ({ analise: a.id, secao: null, texto: a.pergunta, termos: [] }))),
  { analise: "comparar-redes", secao: "grafico", texto: "Quanto cada rede gasta com a folha por aluno, e o IDEB acompanha?", termos: ["folha por aluno", "gasto", "salário", "custo", "ideb"] },
  { analise: "comparar-redes", secao: "gastam", texto: "Que redes gastam mais por aluno e entregam menos IDEB que as redes semelhantes?", termos: ["eficiência", "gasto", "semelhantes", "desempenho"] },
  { analise: "comparar-redes", secao: "redes", texto: "As redes numa tabela: folha por aluno, Fundeb na folha, magistério abaixo do piso e IDEB, com a planilha.", termos: ["piso", "magistério", "fundeb", "tabela", "csv", "planilha"] },
  { analise: "comparar-redes", secao: "matriculas-uf", texto: "Que redes perdem alunos, por etapa, e quais perdem mais que a geração na creche e na pré-escola?", termos: ["matrícula", "matrículas", "creche", "pré-escola", "demografia", "perdem alunos", "evasão"] },
  { analise: "comparar-redes", secao: "repasse", texto: "Quanto cada rede recebe de repasse federal por aluno?", termos: ["fnde", "transferência", "repasse", "salário-educação", "pnae", "merenda", "pnate", "transporte"] },
  { analise: "comparar-redes", secao: "minimos", texto: "A rede aplica os 25% da receita em educação e os 70% do Fundeb na remuneração?", termos: ["mde", "siope", "mínimo constitucional", "25%", "70%", "fundeb", "complementação da união", "vaar", "vaat"] },
  { analise: "comparar-redes", secao: "pdde", texto: "Quanto do PDDE ficou parado nas contas das escolas de cada rede?", termos: ["pdde", "saldo", "conta", "dinheiro na escola", "retido", "parado"] },
  { analise: "comparar-redes", secao: "acumulo", texto: "Quantos profissionais de cada rede têm a carga somada acima de 60 h ou estão na folha de outro município?", termos: ["acúmulo", "carga horária", "dois cargos", "60 horas", "outro município", "folha"] },
  { analise: "comparar-redes", secao: "efetivos", texto: "Quanto do magistério e dos não docentes de cada rede é efetivo, perto da referência do PNE?", termos: ["temporários", "temporário", "efetivos", "concursados", "contratados", "vínculo", "pne", "meta 18"] },
  // #1143 (rodada BC, D-BC-1): a pergunta pode abrir a página já no filtro
  // (`query`); o teste confere que a página lê o parâmetro.
  { analise: "mapa-uf", query: "indicador=magisterio_efetivo", texto: "Onde, no estado, a rede municipal tem menos magistério efetivo na folha, perto da referência do PNE?", termos: ["temporários", "temporário", "efetivos", "concursados", "contratados", "vínculo", "pne", "meta 18", "mapa", "folha"] },
  { analise: "base-analise", query: "blocos=remuneracao", texto: "A folha por escola numa planilha: o gasto com pessoal, a equipe, os temporários e os efetivos da rede.", termos: ["folha", "salário", "remuneração", "equipe", "temporários", "efetivos", "siope", "planilha", "csv", "por escola"] },
].map((p) => {
  const a = TEMAS.flatMap((t) => t.analises).find((x) => x.id === p.analise);
  return { ...p, titulo: a.titulo, rota: `${a.rota}${p.query ? `?${p.query}` : ""}${p.secao ? `#${p.secao}` : ""}` };
});

// As palavras extra de cada análise na pergunta principal.
const TERMOS_ANALISE = {
  "mapa-uf": ["mapa", "estado", "região", "pré-escola", "pdde retido", "ideb"],
  "contexto-ideb": ["território", "setor censitário", "renda", "inse", "gestão", "contexto"],
  mercado: ["rede privada", "vagas", "crianças", "abrir escola", "concorrência", "mercado"],
  clusters: ["agrupamento", "perfil", "semelhantes", "parecidas", "grupos"],
  "comparar-redes": ["redes municipais", "comparar", "uf"],
  "fluxo-redes": ["reprovação", "abandono", "rendimento", "aprovação", "fluxo"],
  ranking: ["ranking", "ordem", "índices", "atendimento", "melhores escolas"],
  "base-analise": ["planilha", "csv", "dados", "microdados", "r", "python", "dicionário", "temporários", "piso", "folha"],
};
for (const p of PERGUNTAS) if (!p.secao && !p.query) p.termos = TERMOS_ANALISE[p.analise] ?? [];

/** Sem acento e em minúsculas. */
export const normalizar = (s) => (s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();

/** As perguntas que casam com todas as palavras do termo (na pergunta, no título ou nas palavras). */
export function buscarPerguntas(termo, perguntas = PERGUNTAS) {
  const palavras = normalizar(termo).split(/\s+/).filter((w) => w.length >= 2);
  if (!palavras.length) return [];
  return perguntas.filter((p) => {
    const alvo = normalizar([p.texto, p.titulo, ...p.termos].join(" "));
    return palavras.every((w) => alvo.includes(w));
  });
}
