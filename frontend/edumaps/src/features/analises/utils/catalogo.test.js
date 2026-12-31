// src/features/analises/utils/catalogo.test.js
// #829: o catálogo das análises: toda rota existe, nada se repete, todo card
// diz a pergunta e o público.
import { describe, it, expect } from "vitest";
import { TEMAS, ROTAS_ANALISES } from "./catalogo.js";
import { matchRoute } from "@/app/routes.js";

describe("catálogo das análises (#829)", () => {
  it("os três temas iniciais, na ordem", () => {
    expect(TEMAS.map((t) => t.id)).toEqual(["mapas", "agrupamentos", "comparacoes"]);
    expect(TEMAS[0].titulo).toBe("Mapas e território");
  });

  it("toda análise leva a uma rota que existe", () => {
    for (const r of ROTAS_ANALISES) expect(matchRoute(r)?.path, r).toBe(r);
  });

  it("nenhuma rota nem id repetido", () => {
    const ids = TEMAS.flatMap((t) => t.analises.map((a) => a.id));
    expect(new Set(ids).size).toBe(ids.length);
    expect(new Set(ROTAS_ANALISES).size).toBe(ROTAS_ANALISES.length);
  });

  it("todo card tem título, pergunta e público", () => {
    for (const a of TEMAS.flatMap((t) => t.analises)) {
      expect(a.titulo && a.pergunta && a.publico, a.id).toBeTruthy();
    }
  });

  it("o mapa da UF e os clusters estão no catálogo", () => {
    expect(ROTAS_ANALISES).toEqual(expect.arrayContaining(["/uf/mapa", "/cluster/geotag"]));
  });
});

// #1126 (BA-01): a busca pela pergunta
import { PERGUNTAS, buscarPerguntas, normalizar } from "./catalogo.js";
import compararSrc from "@/features/comparar-redes/pages/CompararRedesPage.svelte?raw";
import mapaSrc from "@/features/mapa-uf/pages/MapaUfPage.svelte?raw";   // #1143
import baseSrc from "@/features/base-analise/pages/BaseAnalisePage.svelte?raw";   // #1143

describe("a busca pela pergunta (#1126)", () => {
  it("uma pergunta por análise e uma por seção da comparação", () => {
    expect(PERGUNTAS.filter((p) => !p.secao && !p.query)).toHaveLength(8);
    expect(PERGUNTAS.filter((p) => p.analise === "comparar-redes" && p.secao)).toHaveLength(9);
  });
  it("cada seção do catálogo existe na página", () => {
    for (const p of PERGUNTAS.filter((x) => x.analise === "comparar-redes" && x.secao)) {
      expect(compararSrc, p.secao).toContain(`<Secao id="${p.secao}"`);
    }
  });
  it("toda seção da comparação está no catálogo", () => {
    const ids = [...compararSrc.matchAll(/<Secao id="([^"]+)"/g)].map((m) => m[1]);
    const cat = PERGUNTAS.filter((p) => p.analise === "comparar-redes").map((p) => p.secao);
    expect(ids.filter((id) => !cat.includes(id))).toEqual([]);
  });
  it("#1143: a pergunta com filtro leva a um parâmetro que a página lê", () => {
    const src = { "mapa-uf": mapaSrc, "base-analise": baseSrc };
    const com = PERGUNTAS.filter((p) => p.query);
    expect(com.map((p) => p.rota)).toEqual(["/uf/mapa?indicador=magisterio_efetivo", "/base-analise?blocos=remuneracao"]);
    for (const p of com) {
      const [chave] = p.query.split("=");
      expect(src[p.analise], p.rota).toContain(`get("${chave}")`);
    }
    expect(buscarPerguntas("efetivos mapa").map((p) => p.rota)).toEqual(["/uf/mapa?indicador=magisterio_efetivo"]);
    expect(buscarPerguntas("folha planilha").map((p) => p.analise)).toContain("base-analise");
  });
  it("sem acento e por todas as palavras", () => {
    expect(normalizar("Acúmulo")).toBe("acumulo");
    expect(buscarPerguntas("temporarios").map((p) => p.secao)).toContain("efetivos");
    expect(buscarPerguntas("pdde").map((p) => p.rota)).toContain("/municipio/comparar-redes#pdde");
    expect(buscarPerguntas("fundeb 70").map((p) => p.secao)).toEqual(["minimos"]);
    expect(buscarPerguntas("x")).toEqual([]);
    expect(buscarPerguntas("zzzz")).toEqual([]);
  });
});
