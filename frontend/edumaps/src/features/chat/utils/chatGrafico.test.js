// src/features/chat/utils/chatGrafico.test.js
import { describe, it, expect } from "vitest";
import { graficoDoChat, linhasGrafico, descricaoGraficoChat, pearson } from "./chatGrafico.js";

const layout = { title: { text: "Título" }, xaxis: { title: "rede" }, yaxis: { title: "total" } };

describe("graficoDoChat", () => {
  it("barra", () => {
    const spec = graficoDoChat({ data: [{ x: ["A", "B"], y: [1, 2], type: "bar" }], layout });
    expect(spec).toEqual({
      tipo: "barra",
      titulo: "Título",
      xRotulo: "rede",
      yRotulo: "total",
      pontos: [{ key: "A", value: 1 }, { key: "B", value: 2 }],
    });
    expect(linhasGrafico(spec)).toEqual([
      { group: "total", key: "A", value: 1 },
      { group: "total", key: "B", value: 2 },
    ]);
  });

  it("linha (scatter) com anos numéricos", () => {
    const spec = graficoDoChat({
      data: [{ x: [2021, 2022], y: [5.1, "5.4"], type: "scatter", mode: "lines+markers" }],
      layout,
    });
    expect(spec.tipo).toBe("linha");
    expect(spec.pontos).toEqual([{ key: "2021", value: 5.1 }, { key: "2022", value: 5.4 }]);
  });

  it("dispersão (#832): x e y numéricos, o nome do ponto e o r de Pearson", () => {
    const spec = graficoDoChat({
      data: [{ x: [4, "5", 6, null], y: [4.5, 5.5, 6.5, 7], text: ["A", "B", "", "D"], type: "scatter", mode: "markers" }],
      layout: { title: { text: "IDEB x INSE" }, xaxis: { title: "inse" }, yaxis: { title: "ideb" } },
    });
    expect(spec.tipo).toBe("dispersao");
    expect(spec.pontos).toEqual([{ key: "A", x: 4, y: 4.5 }, { key: "B", x: 5, y: 5.5 }, { key: "Ponto 3", x: 6, y: 6.5 }]);
    expect(spec.r).toBeCloseTo(1, 10);
    expect(linhasGrafico(spec)[0]).toEqual({ group: "ideb", nome: "A", x: 4, y: 4.5 });
    expect(descricaoGraficoChat(spec)).toBe(
      'Gráfico de dispersão "IDEB x INSE": ideb contra inse, 3 pontos. r de Pearson = 1,00 (associação, não causa). A: 4; 4,5 | B: 5; 5,5 | Ponto 3: 6; 6,5.');
  });

  it("dispersão: a linha (lines+markers) segue linha", () => {
    expect(graficoDoChat({ data: [{ x: [1, 2], y: [3, 4], type: "scatter", mode: "lines+markers" }] }).tipo).toBe("linha");
    expect(graficoDoChat({ data: [{ x: [1, 2], y: [3, 4], type: "scatter", mode: ["markers"] }] }).tipo).toBe("dispersao");
  });

  it("pearson: null com menos de 3 pontos ou sem variação; negativo na relação inversa", () => {
    expect(pearson([{ x: 1, y: 1 }, { x: 2, y: 2 }])).toBeNull();
    expect(pearson([{ x: 1, y: 1 }, { x: 1, y: 2 }, { x: 1, y: 3 }])).toBeNull();
    expect(pearson([{ x: 1, y: 3 }, { x: 2, y: 2 }, { x: 3, y: 1 }])).toBeCloseTo(-1, 10);
  });

  it("dispersão: a descrição corta em 20 pontos e manda à tabela", () => {
    const n = 25;
    const spec = graficoDoChat({ data: [{ x: [...Array(n).keys()], y: [...Array(n).keys()].map((i) => i * 2), type: "scatter", mode: "markers" }] });
    expect(descricaoGraficoChat(spec)).toContain("E mais 5 pontos na tabela.");
  });

  it("pizza: grupo = categoria", () => {
    const spec = graficoDoChat({
      data: [{ labels: ["Urbana", "Rural"], values: [70, 30], type: "pie", hole: 0.3 }],
      layout: { title: { text: "Localização" } },
    });
    expect(spec.tipo).toBe("pizza");
    expect(linhasGrafico(spec)).toEqual([
      { group: "Urbana", key: "Urbana", value: 70 },
      { group: "Rural", key: "Rural", value: 30 },
    ]);
    expect(descricaoGraficoChat(spec)).toBe('Gráfico de pizza "Localização". Urbana: 70; Rural: 30.');
  });

  it("aceita escalares embrulhados pelo Plumber (arrays de 1) e vetor de 1 desembrulhado", () => {
    const spec = graficoDoChat({
      data: [{ x: "Única", y: 7, type: ["bar"] }],
      layout: { title: { text: ["T"] }, xaxis: { title: ["x"] }, yaxis: { title: ["y"] } },
    });
    expect(spec).toMatchObject({ tipo: "barra", titulo: "T", xRotulo: "x", pontos: [{ key: "Única", value: 7 }] });
  });

  it("descarta valores não numéricos", () => {
    const spec = graficoDoChat({ data: [{ x: ["A", "B", "C"], y: [1, null, "x"], type: "bar" }] });
    expect(spec.pontos).toEqual([{ key: "A", value: 1 }]);
    expect(spec.titulo).toBe("");
  });

  it.each([
    ["null", null],
    ["string", "grafico"],
    ["array", [1, 2]],
    ["sem data", { layout }],
    ["tipo desconhecido", { data: [{ type: "heatmap", z: [[1]] }] }],
    ["sem pontos numéricos", { data: [{ x: ["A"], y: [null], type: "bar" }] }],
    ["traço inválido", { data: ["x"] }],
  ])("formato irreconhecível (%s) → null", (_, chart) => {
    expect(graficoDoChat(chart)).toBeNull();
  });
});
