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
