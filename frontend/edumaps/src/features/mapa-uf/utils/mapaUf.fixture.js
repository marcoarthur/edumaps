// src/features/mapa-uf/utils/mapaUf.fixture.js
// #825: uma resposta de /api/redes/mapa-uf (geração da pré até 2029) e a malha.
const mun = (codigo_ibge, municipio, nm_rgint, valor, classe) => ({ codigo_ibge, municipio, cd_rgint: nm_rgint === "São Paulo" ? "3501" : "3510", nm_rgint, valor, classe });

export const DADOS = {
  uf: "SP", versao: "mapa-uf-v1", indicador: "geracao_futura", rotulo: "As crianças da pré-escola até o último ano nascido",
  explica: "A variação das crianças da idade da pré-escola.", escala: "divergente", unidade: "pct", fonte: "SINASC (DATASUS)",
  etapa: "pre_escola", rotulo_etapa: "Pré-escola", periodo: { de: 2025, ate: 2029 }, quebras: [-15, -5, 5, 15], cortes: null,
  classes: [
    { classe: 1, texto: "queda de 15% ou mais", n: 2 }, { classe: 2, texto: "queda de 5% a 15%", n: 1 },
    { classe: 3, texto: "entre −5% e +5%", n: 1 }, { classe: 4, texto: "alta de 5% a 15%", n: 1 }, { classe: 5, texto: "alta de 15% ou mais", n: 0 },
  ],
  sem_dado: 1, n_municipios: 6,
  concentracao: {
    n: 5, n_critica: 2, pct_uf: 40, razao_minima: 1.5, min_municipios: 3, espalhada: false,
    regioes: [
      { cd_rgint: "3501", regiao: "São Paulo", n: 3, n_critica: 2, pct: 66.7 },
      { cd_rgint: "3510", regiao: "Campinas", n: 2, n_critica: 0, pct: 0 },
    ],
    destaque: { cd_rgint: "3501", regiao: "São Paulo", n: 3, n_critica: 2, pct: 66.7, razao: 1.7 },
  },
  municipios: [
    mun("3513801", "Diadema", "São Paulo", -21.2, 1),
    mun("3547809", "Santo André", "São Paulo", -16, 1),
    mun("3550308", "São Paulo", "São Paulo", -8.4, 2),
    mun("3509502", "Campinas", "Campinas", 1.2, 3),
    mun("3552403", "Sumaré", "Campinas", 6, 4),
    mun("3501608", "Americana", "Campinas", null, null),
  ],
  indicadores: [
    { id: "geracao_futura", rotulo: "As crianças da pré-escola até o último ano nascido", escala: "divergente", etapas: [{ id: "pre_escola", rotulo: "Pré-escola" }] },
    { id: "ideb", rotulo: "O IDEB da rede municipal", escala: "quintis", etapas: [{ id: "anos_iniciais", rotulo: "Anos iniciais" }, { id: "anos_finais", rotulo: "Anos finais" }] },
    { id: "pdde_retido", rotulo: "O PDDE retido sem pagamento", escala: "pdde", etapas: [] },
  ],
};

export const MALHA = {
  type: "FeatureCollection",
  features: DADOS.municipios.map((m, i) => ({
    type: "Feature", id: m.codigo_ibge, properties: { codigo_ibge: m.codigo_ibge, municipio: m.municipio, regiao: m.nm_rgint },
    geometry: { type: "Polygon", coordinates: [[[i, 0], [i + 1, 0], [i + 1, 1], [i, 0]]] },
  })),
};
