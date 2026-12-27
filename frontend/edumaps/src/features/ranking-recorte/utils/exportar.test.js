import { describe, it, expect } from "vitest";
import { rotuloRecorte, tabelaRedes, tabelaEscolas, nomeCsvEscolas, colunasFontes, comFontes, SEM_FONTES } from "./exportar.js";
import { REDES_FIXTURE, ESCOLAS_FIXTURE } from "../mocks/fixtures.js";

describe("CSVs do ranking com o recorte em toda linha (#448)", () => {
  it("rótulo do recorte vem da resposta", () => {
    expect(rotuloRecorte({ uf: "ES" })).toBe("UF:ES");
    expect(rotuloRecorte({ regiao: { id: "NE", nome: "Nordeste" }, porte: "10_20mil" })).toBe("regiao:NE");
    expect(rotuloRecorte({ nacional: true })).toBe("BR");
  });

  it("redes: recorte, porte filtrado e mínimo no fim de cada linha", () => {
    const r = { ...REDES_FIXTURE, recorte: { regiao: { id: "NE", nome: "Nordeste" }, porte: "10_20mil" }, minimo_escolas: 5 };
    const t = tabelaRedes(r, r.redes);
    expect(t.cabecalho.slice(-4)).toEqual(["recorte", "porte_filtro", "minimo_escolas", "rede"]);
    expect(t.linhas).toHaveLength(3);
    for (const l of t.linhas) expect(l.slice(-4)).toEqual(["regiao:NE", "10_20mil", 5, "municipal"]);
  });

  it("redes: a rede estadual na coluna rede (#1085)", () => {
    const r = { ...REDES_FIXTURE, rede: { id: "estadual", rotulo: "rede estadual", escolas: "escolas estaduais" } };
    for (const l of tabelaRedes(r, r.redes).linhas) expect(l.at(-1)).toBe("estadual");
  });

  it("redes: as duas posições, com nome (#453)", () => {
    const t = tabelaRedes(REDES_FIXTURE, REDES_FIXTURE.redes);
    expect(t.cabecalho.slice(0, 3)).toEqual(["posicao_valor", "posicao_variacao", "codigo_ibge"]);
    expect(t.linhas[1].slice(0, 3)).toEqual([2, 1, "3203304"]);
    expect(t.linhas[0].slice(0, 2)).toEqual([1, null]);
  });

  it("redes: escolas_variacao depois da variação (#499)", () => {
    const t = tabelaRedes(REDES_FIXTURE, REDES_FIXTURE.redes);
    const i = t.cabecalho.indexOf("escolas_variacao");
    expect(t.cabecalho[i - 1]).toBe("variacao_2021_2023");
    expect(t.linhas[2][i]).toBe(40);
    expect(t.linhas[2][i - 1]).toBe(-0.3);
  });

  it("redes: escolas fora de funcionamento e o Censo da regra (#508)", () => {
    const t = tabelaRedes(REDES_FIXTURE, REDES_FIXTURE.redes);
    const i = t.cabecalho.indexOf("escolas_fora");
    expect(t.cabecalho[i - 1]).toBe("escolas");
    expect(t.linhas.map((l) => l[i])).toEqual([0, 0, 7]);
    const c = t.cabecalho.indexOf("ano_censo");
    expect(t.cabecalho[c + 1]).toBe("recorte");
    expect(t.linhas[0][c]).toBe(2025);
  });

  it("redes de uma UF sem porte: porte_filtro vazio", () => {
    const t = tabelaRedes(REDES_FIXTURE, REDES_FIXTURE.redes);
    expect(t.linhas[0].slice(-4)).toEqual(["UF:ES", "", 3, "municipal"]);
  });

  it("escolas: município e rede filtrada em cada linha", () => {
    const t = tabelaEscolas(ESCOLAS_FIXTURE, ESCOLAS_FIXTURE.escolas);
    expect(t.cabecalho.slice(-4)).toEqual(["codigo_ibge", "municipio", "uf", "rede_filtro"]);
    expect(t.linhas[1].slice(-4)).toEqual(["3205309", "Vitória", "ES", "municipal"]);
    expect(tabelaEscolas({ ...ESCOLAS_FIXTURE, rede: null }, ESCOLAS_FIXTURE.escolas).linhas[0].at(-1)).toBe("");
  });

  it("escolas, infraestrutura básica: coluna faltam (#457)", () => {
    const e = { ...ESCOLAS_FIXTURE, indicador: { id: "infraestrutura_basica", label: "Infraestrutura básica", maximo: 4 } };
    const lista = [
      { ...ESCOLAS_FIXTURE.escolas[0], valor: 1, faltam: ["água", "energia", "esgoto"] },
      { ...ESCOLAS_FIXTURE.escolas[1], valor: 4, faltam: [] },
    ];
    const t = tabelaEscolas(e, lista);
    expect(t.cabecalho.slice(4, 7)).toEqual(["infraestrutura_basica_2023", "faltam", "inse"]);
    expect(t.linhas.map((l) => l[5])).toEqual(["água, energia, esgoto", ""]);
    expect(tabelaEscolas(ESCOLAS_FIXTURE, ESCOLAS_FIXTURE.escolas).cabecalho).not.toContain("faltam");
  });

  it("escolas, índice do EduMaps: versao_indice em toda linha (#462)", () => {
    const e = { ...ESCOLAS_FIXTURE, indicador: { id: "diversidade_discente", label: "Diversidade Discente", versao: "indices-v2" } };
    const t = tabelaEscolas(e, ESCOLAS_FIXTURE.escolas);
    expect(t.cabecalho.at(-1)).toBe("versao_indice");
    for (const l of t.linhas) expect(l.at(-1)).toBe("indices-v2");
    expect(tabelaEscolas(ESCOLAS_FIXTURE, ESCOLAS_FIXTURE.escolas).cabecalho).not.toContain("versao_indice");
  });

  it("nome do CSV das escolas leva a versão só com índice do EduMaps (#465)", () => {
    const e = { ...ESCOLAS_FIXTURE, indicador: { id: "diversidade_discente", versao: "indices-v2" } };
    expect(nomeCsvEscolas(e)).toBe(`ranking-escolas-${e.municipio.codigo_ibge}-diversidade_discente-${e.ano}-indices-v2.csv`);
    expect(nomeCsvEscolas(ESCOLAS_FIXTURE)).toBe(`ranking-escolas-${ESCOLAS_FIXTURE.municipio.codigo_ibge}-${ESCOLAS_FIXTURE.indicador.id}-${ESCOLAS_FIXTURE.ano}.csv`);
  });
});

describe("fontes em toda linha do CSV (#550)", () => {
  const FONTES = [
    { nome: "Censo Escolar", orgao: "INEP", periodo: { texto: "2025" }, carga: { data: "2026-10-14" }, url: "https://inep/censo" },
    { nome: "IDEB e SAEB", orgao: "INEP", periodo: { texto: "2005–2023" }, carga: null, url: "https://inep/ideb" },
  ];

  it("nomes, órgão e data da carga; links na mesma ordem", () => {
    expect(colunasFontes(FONTES)).toEqual([
      "Censo Escolar 2025 (INEP, carga em 14/10/2026) | IDEB e SAEB 2005–2023 (INEP, carga não registrada)",
      "https://inep/censo | https://inep/ideb",
    ]);
  });

  it("sem catálogo, o aviso no lugar", () => {
    expect(colunasFontes(null)).toEqual([SEM_FONTES, ""]);
    expect(colunasFontes([])).toEqual([SEM_FONTES, ""]);
  });

  it("as duas colunas no fim de cada linha, sem ponto e vírgula", () => {
    const t = comFontes({ cabecalho: ["a"], linhas: [[1], [2]] }, FONTES);
    expect(t.cabecalho).toEqual(["a", "fontes", "fontes_links"]);
    expect(t.linhas.map((l) => l.length)).toEqual([3, 3]);
    expect(t.linhas[1][1]).toBe(t.linhas[0][1]);
    expect(t.linhas[0].join("")).not.toContain(";");
  });
});
