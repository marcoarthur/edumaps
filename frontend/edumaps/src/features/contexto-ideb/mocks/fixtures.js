// src/features/contexto-ideb/mocks/fixtures.js
// #692: respostas de GET /api/redes/:codigo_ibge/contexto-ideb (#691), no
// formato da API. Valores de São José dos Campos, anos finais (base local).
const fator = (id, grupo, rotulo, esperado, rho, ic, tipo, forca, confirma, n = 45, ano = 2022) =>
  ({ id, grupo, rotulo, esperado, rho, pearson: rho, ic95: ic, tipo, forca, confirma, n, ano });

export const CONTEXTO_SJC = {
  codigo_ibge: "3549904", etapa: "anos_finais", versao: "contexto-v3", n_escolas: 45, min_escolas: 15, rede_pequena: false,
  anos: { ideb: 2023, inse: 2023, distorcao: 2023, censo_escolar: 2025, censo_demografico: 2022, territorio: 2025 },
  grupos: [{ id: "territorio", rotulo: "O território" }, { id: "alunos", rotulo: "Os alunos" }, { id: "gestao", rotulo: "A gestão e a estrutura" }],
  avisos: [
    "Associação não é causa: o IDEB e os fatores podem variar juntos por motivos que a base não mede.",
    "A correlação é entre escolas, não entre alunos: ela não descreve cada estudante (falácia ecológica).",
  ],
  leitura: "O IDEB das escolas desta rede acompanha o território e o perfil dos alunos mais do que os fatores de gestão e estrutura medidos.",
  aviso_cor: "A cor mede a desigualdade do território e da matrícula, não um atributo dos alunos. Nesta rede, com o nível socioeconômico (INSE) na conta, a relação com a % de pessoas pretas no setor some: ela acompanha a renda e o perfil socioeconômico das escolas.",
  fatores: [
    { ...fator("renda_media", "territorio", "Renda média do responsável no setor", 1, 0.63, [0.42, 0.78], "positiva", "forte", true, 44),
      parcial: { rho: 0.19, ic95: [-0.12, 0.49], n: 44, tipo: "some", no_limite: false }, no_limite: false },
    { ...fator("pct_preta", "territorio", "% de pessoas pretas no setor", -1, -0.5, [-0.72, -0.15], "negativa", "forte", true, 33),
      parcial: { rho: -0.21, ic95: [-0.52, 0.01], n: 33, tipo: "some", no_limite: true }, no_limite: false },
    { ...fator("pct_analfabeto_15mais", "territorio", "% de analfabetos (15 anos ou mais) no setor", -1, -0.32, [-0.59, 0.01], "nula", null, null, 39),
      no_limite: true },
    fator("inse", "alunos", "Nível socioeconômico (INSE) da escola", 1, 0.8, [0.67, 0.89], "positiva", "forte", true, 45, 2023),
    { ...fator("pct_doc_licenciatura", "gestao", "% de docentes com licenciatura", 1, 0.15, [-0.07, 0.36], "nula", null, null, 45, 2025),
      parcial: { rho: 0, ic95: [-0.24, 0.22], n: 45, tipo: "nula_antes" } },
    { id: "ird", grupo: "gestao", rotulo: "Regularidade docente (IRD)", tipo: "a_carregar", n: 0, rho: null, pearson: null, ic95: [null, null] },
  ],
};

const ESC = (id, nome, ideb, renda, preta) => ({ co_entidade: id, escola: nome, ideb, renda_media: renda, pct_preta: preta,
  pct_analfabeto_15mais: 0.02, pct_esgoto_inadequado: 0, inse: 5.5, pct_brancos_matricula: 0.6, distorcao: 2, pct_doc_licenciatura: 1, infraestrutura: 0.8 });
CONTEXTO_SJC.extremos = {
  n_por_lado: 2,
  maiores: [ESC("35000011", "EMEF Sebastiana", 7, 4200, 0.03), ESC("35000012", "EMEF Waldemar", 6.8, 4000, 0.04)],
  menores: [ESC("35000021", "EMEF Alvaro", 4.4, 1600, 0.15), ESC("35000022", "EMEF Maria", 4.8, 1700, 0.14)],
  comparacao: [
    { id: "renda_media", grupo: "territorio", rotulo: "Renda média do responsável no setor", medida: "razao", unidade: "vezes", media_maiores: 4100, media_menores: 1650, n_maiores: 2, n_menores: 2, valor: 2.48 },
    { id: "pct_preta", grupo: "territorio", rotulo: "% de pessoas pretas no setor", medida: "diferenca", unidade: "p.p.", media_maiores: 0.035, media_menores: 0.145, n_maiores: 2, n_menores: 2, valor: -11 },
    { id: "inse", grupo: "alunos", rotulo: "Nível socioeconômico (INSE) da escola", medida: "diferenca", unidade: "pontos", media_maiores: 5.9, media_menores: 5.12, n_maiores: 2, n_menores: 2, valor: 0.78 },
    { id: "infraestrutura", grupo: "gestao", rotulo: "Infraestrutura (parte de 5 itens)", medida: "diferenca", unidade: "p.p.", media_maiores: null, media_menores: null, n_maiores: 0, n_menores: 0, valor: null },
  ],
};

export const CONTEXTO_PEQUENA = {
  codigo_ibge: "1100015", etapa: "anos_iniciais", versao: "contexto-v3", n_escolas: 5, min_escolas: 15, rede_pequena: true,
  anos: { ideb: 2023 }, grupos: [], fatores: [], avisos: [],
  extremos: { n_por_lado: 0, maiores: [], menores: [], comparacao: [], motivo: "São 3 escolas com IDEB nesta etapa; o quadro precisa de 4 ou mais." },
  leitura: "Rede pequena demais para esta leitura: 5 escolas com IDEB nesta etapa (o mínimo é 15).",
};

// #693: GET /api/redes/:codigo_ibge/territorio
export const TERRITORIO_SJC = {
  codigo_ibge: "3549904", etapa: "anos_iniciais", indicador: "renda_media", versao: "contexto-v3",
  edicao_ideb: 2023, media_ideb: 6.86, recorte: "municipio", n_setores_municipio: 2, limite_setores: 5000,
  cortes: [2133.53, 2682.41, 3561.32, 5910.44],
  cortes_ideb: [6.3, 6.7, 7.1, 7.4],
  resumo: { abaixo: 1, media_ou_acima: 1, sem_ideb: 4, sem_setor: 0 },
  // #827: dois níveis; os distritos, o padrão
  divisoes: {
    nivel: "distrito", padrao: "distrito", minimo: 8,
    niveis: [
      { nivel: "distrito", rotulo: "Distritos", n_areas: 3, n_coloridas: 2, cobertura: 1 },
      { nivel: "bairro", rotulo: "Bairros", n_areas: 35, n_coloridas: 1, cobertura: 0.958 },
    ],
    areas: { type: "FeatureCollection", features: [
      { type: "Feature", properties: { codigo: "D1", nome: "Distrito Norte", n_escolas: 20, n_ideb: 10, abaixo: 5, prop_abaixo: 0.5, colorida: true, classe: 3 },
        geometry: { type: "Polygon", coordinates: [[[-45.89, -23.2], [-45.87, -23.2], [-45.87, -23.18], [-45.89, -23.2]]] } },
      { type: "Feature", properties: { codigo: "D2", nome: "Distrito Sul", n_escolas: 70, n_ideb: 54, abaixo: 25, prop_abaixo: 0.463, colorida: true, classe: 3 },
        geometry: { type: "Polygon", coordinates: [[[-45.91, -23.26], [-45.89, -23.26], [-45.89, -23.24], [-45.91, -23.26]]] } },
      { type: "Feature", properties: { codigo: "D3", nome: "Distrito Leste", n_escolas: 3, n_ideb: 1, abaixo: 1, prop_abaixo: 1, colorida: false, classe: null },
        geometry: { type: "Polygon", coordinates: [[[-45.8, -23.2], [-45.79, -23.2], [-45.79, -23.19], [-45.8, -23.2]]] } },
    ] },
  },
  escolas: [
    { co_entidade: "35000001", escola: "EMEF Alta", lat: -23.19, lon: -45.88, ideb: 7.2, classe: "media_ou_acima", quintil: 5, area: "Distrito Norte", codigo_setor: "A",
      renda_media: 6000, pct_preta: 0.03, pct_analfabeto_15mais: 0.01, pct_esgoto_inadequado: 0, pct_agua_sem_rede: 0, area_1km: true },
    { co_entidade: "35000002", escola: "EMEF Baixa", lat: -23.25, lon: -45.9, ideb: 6.1, classe: "abaixo", quintil: 1, area: "Distrito Sul", codigo_setor: "B",
      renda_media: 1800, pct_preta: 0.12, pct_analfabeto_15mais: 0.05, pct_esgoto_inadequado: null, pct_agua_sem_rede: 0.02, area_1km: false },
  ],
  setores: { type: "FeatureCollection", features: [
    { type: "Feature", properties: { codigo_setor: "A", valor: 6000, classe: 5 }, geometry: { type: "Polygon", coordinates: [[[-45.89, -23.2], [-45.87, -23.2], [-45.87, -23.18], [-45.89, -23.18], [-45.89, -23.2]]] } },
    { type: "Feature", properties: { codigo_setor: "B", valor: 1800, classe: 1 }, geometry: { type: "Polygon", coordinates: [[[-45.91, -23.26], [-45.89, -23.26], [-45.89, -23.24], [-45.91, -23.24], [-45.91, -23.26]]] } },
  ] },
};

// #695: GET /api/redes/:codigo_ibge/contexto-ideb/entre-redes
export const ENTRE_SJC = {
  codigo_ibge: "3549904", municipio: "São José dos Campos", uf: "SP", etapa: "anos_iniciais", versao: "contexto-v3",
  porte_rede: "mais_500mil", filtro_porte: false, min_escolas: 15, calculado: true, calculado_em: "2026-12-01 15:40:00", n_redes: 3,
  fatores: [
    { id: "renda_media", grupo: "territorio", rotulo: "Renda média do responsável no setor", esperado: 1, n_redes: 3, mediana: 0.37, p25: 0.2, p75: 0.45,
      parte_sinal_esperado: 0.67, parte_confirma: 0.33, n_nulas: 1, n_com_parcial: 2, parte_resiste_inse: 0.5,
      redes: [{ codigo_ibge: "3500001", municipio: "Rede A", rho: -0.4, tipo: "negativa" }, { codigo_ibge: "3500002", municipio: "Rede B", rho: 0.37, tipo: "nula" },
              { codigo_ibge: "3549904", municipio: "São José dos Campos", rho: 0.49, tipo: "positiva" }],
      rede: { rho: 0.49, tipo: "positiva", percentil: 0.67 },
      fogem: [{ codigo_ibge: "3500001", municipio: "Rede A", rho: -0.4 }] },
    { id: "inse", grupo: "alunos", rotulo: "Nível socioeconômico (INSE) da escola", esperado: 1, n_redes: 0, redes: [], fogem: [] },
  ],
};

// #880/#881: a rede de SJC, anos iniciais, por caso, com a série das medianas
export const DECOMPOSTO_SJC = {
  versao: "ideb-decomposto-v2", fonte: "IDEB e SAEB (INEP), por escola", etapa: "anos_iniciais", rede: "municipal", ano: 2023,
  limiar: 0.3, mediana_n: 5.6, contagem: { aprendizado: 2, fluxo: 1, os_dois: 1 }, sem_decompor: 1,
  frase: "Nos anos iniciais de 2023, 4 escolas municipais com o IDEB decomposto: o fluxo (a reprovação e o abandono) tira 0,3 ponto ou mais em 2.",
  escolas: [
    { id_escola: 35000101, nome: "EMEF Rio Acima", n: 5.0, p: 0.86, ideb: 4.3, sem_fluxo: 5.0, perda_fluxo: 0.7, caso: "os_dois" },
    { id_escola: 35000102, nome: "EMEF Vila Nova", n: 5.9, p: 0.92, ideb: 5.4, sem_fluxo: 5.9, perda_fluxo: 0.47, caso: "fluxo" },
    { id_escola: 35000103, nome: "EMEF Centro", n: 6.1, p: 0.99, ideb: 6.0, sem_fluxo: 6.1, perda_fluxo: 0.06, caso: "aprendizado" },
    { id_escola: 35000104, nome: "EMEF Jardim", n: 5.2, p: 0.98, ideb: 5.1, sem_fluxo: 5.2, perda_fluxo: 0.1, caso: "aprendizado" },
  ],
  serie: {
    origem: "mediana_escolas",
    fonte: "IDEB e SAEB (INEP), a escola mediana de cada edição: o INEP não divulga esta rede",
    edicoes: [{ ano: 2019, escolas: 30, n: 5.4, p: 0.91, ideb: 4.9 }, { ano: 2023, escolas: 4, n: 5.55, p: 0.95, ideb: 5.25 }],
    frase: "De 2019 a 2023, a escola mediana da rede municipal foi de 5,40 para 5,55 na nota padronizada e de 0,91 para 0,95 no rendimento.",
    aviso: "O número de escolas com IDEB muda de uma edição para outra (de 4 a 30), pela participação no SAEB: as medianas não comparam sempre as mesmas escolas.",
  },
};

// #928 (ideb-decomposto-v2): a mesma rede com a série oficial do INEP
export const DECOMPOSTO_SJC_OFICIAL = {
  ...DECOMPOSTO_SJC,
  serie: {
    origem: "inep",
    fonte: "IDEB da rede (INEP), com a nota padronizada e o indicador de rendimento",
    edicoes: [{ ano: 2019, n: 5.31, p: 0.94, ideb: 5.0 }, { ano: 2023, n: 5.62, p: 0.97, ideb: 5.5 }],
    frase: "De 2019 a 2023, a rede municipal foi de 5,31 para 5,62 na nota padronizada e de 0,94 para 0,97 no rendimento.",
  },
};

// #882: as redes pelo quanto o fluxo tira
export const FLUXO_REDES = {
  versao: "ideb-decomposto-v2", fonte: "IDEB e SAEB (INEP), por escola", etapa: "anos_finais", uf: null, ano: 2023,
  min_escolas: 15, limiar: 0.5, limiar_escola: 0.3, n_redes: 2, redes_acima: 1,
  frase: "Nos anos finais de 2023, em 1 das 2 redes municipais do país com 15 escolas ou mais com IDEB, o fluxo (a reprovação e o abandono) tira 0,5 ponto ou mais do IDEB da escola mediana.",
  aviso: "O fluxo depende também da rede (a política de aprovação, o transporte, a distorção idade-série), não só da escola. A ordem é descritiva, não uma nota das redes.",
  redes: [
    { codigo_ibge: "1505007", municipio: "Oeiras do Pará", uf: "PA", escolas: 17, perda: 1.58, n: 3.9, p: 0.55, ideb: 2.2, escolas_fluxo: 17 },
    { codigo_ibge: "3554102", municipio: "Taubaté", uf: "SP", escolas: 34, perda: 0.06, n: 5.14, p: 0.99, ideb: 5.1, escolas_fluxo: 1 },
  ],
};
