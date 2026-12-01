// src/features/contexto-ideb/mocks/fixtures.js
// #692: respostas de GET /api/redes/:codigo_ibge/contexto-ideb (#691), no
// formato da API. Valores de São José dos Campos, anos finais (base local).
const fator = (id, grupo, rotulo, esperado, rho, ic, tipo, forca, confirma, n = 45, ano = 2022) =>
  ({ id, grupo, rotulo, esperado, rho, pearson: rho, ic95: ic, tipo, forca, confirma, n, ano });

export const CONTEXTO_SJC = {
  codigo_ibge: "3549904", etapa: "anos_finais", versao: "contexto-v2", n_escolas: 45, min_escolas: 15, rede_pequena: false,
  anos: { ideb: 2023, inse: 2023, distorcao: 2023, censo_escolar: 2025, censo_demografico: 2022, territorio: 2025 },
  grupos: [{ id: "territorio", rotulo: "O território" }, { id: "alunos", rotulo: "Os alunos" }, { id: "gestao", rotulo: "A gestão e a estrutura" }],
  avisos: [
    "Associação não é causa: o IDEB e os fatores podem variar juntos por motivos que a base não mede.",
    "A correlação é entre escolas, não entre alunos: ela não descreve cada estudante (falácia ecológica).",
  ],
  leitura: "O IDEB das escolas desta rede acompanha o território e o perfil dos alunos mais do que os fatores de gestão e estrutura medidos.",
  fatores: [
    fator("renda_media", "territorio", "Renda média do responsável no setor", 1, 0.63, [0.42, 0.78], "positiva", "forte", true, 44),
    fator("pct_preta", "territorio", "% de pessoas pretas no setor", -1, -0.5, [-0.72, -0.15], "negativa", "forte", true, 33),
    fator("inse", "alunos", "Nível socioeconômico (INSE) da escola", 1, 0.8, [0.67, 0.89], "positiva", "forte", true, 45, 2023),
    fator("pct_doc_licenciatura", "gestao", "% de docentes com licenciatura", 1, 0.15, [-0.07, 0.36], "nula", null, null, 45, 2025),
    { id: "ird", grupo: "gestao", rotulo: "Regularidade docente (IRD)", tipo: "a_carregar", n: 0, rho: null, pearson: null, ic95: [null, null] },
  ],
};

export const CONTEXTO_PEQUENA = {
  codigo_ibge: "1100015", etapa: "anos_iniciais", versao: "contexto-v2", n_escolas: 5, min_escolas: 15, rede_pequena: true,
  anos: { ideb: 2023 }, grupos: [], fatores: [], avisos: [],
  leitura: "Rede pequena demais para esta leitura: 5 escolas com IDEB nesta etapa (o mínimo é 15).",
};
