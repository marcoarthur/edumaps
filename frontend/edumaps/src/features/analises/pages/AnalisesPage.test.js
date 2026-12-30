// src/features/analises/pages/AnalisesPage.test.js
// #829: a página de Análises: um bloco por tema e um card por análise.
import { describe, it, expect } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import AnalisesPage from "./AnalisesPage.svelte";
import { TEMAS } from "../utils/catalogo.js";

describe("AnalisesPage (#829)", () => {
  it("um bloco por tema, com o título", () => {
    render(AnalisesPage);
    const temas = screen.getAllByTestId("tema");
    expect(temas).toHaveLength(TEMAS.length);
    expect(within(temas[0]).getByRole("heading", { level: 2 })).toHaveTextContent("Mapas e território");
    expect(within(temas[1]).getByRole("heading", { level: 2 })).toHaveTextContent("Agrupamentos");
  });

  it("os cards levam às análises, com a pergunta", () => {
    render(AnalisesPage);
    const cards = screen.getAllByTestId("card-analise");
    expect(cards).toHaveLength(TEMAS.flatMap((t) => t.analises).length);
    const mapa = cards.find((c) => c.dataset.analise === "mapa-uf");
    expect(mapa).toHaveAttribute("href", "/uf/mapa");
    expect(mapa).toHaveTextContent("Onde, no estado");
    expect(cards.find((c) => c.dataset.analise === "clusters")).toHaveAttribute("href", "/cluster/geotag");
  });

  it("cada card tem o seu desenho (SVG decorativo), nunca o genérico", () => {
    render(AnalisesPage);
    for (const card of screen.getAllByTestId("card-analise")) {
      const svg = card.querySelector("svg[data-ilustracao]");
      expect(svg?.getAttribute("data-ilustracao"), card.dataset.analise).toBe(card.dataset.analise);
      expect(svg).toHaveAttribute("aria-hidden", "true");
      // o genérico (análise sem desenho) é só um retângulo
      expect(svg.querySelectorAll("*").length, card.dataset.analise).toBeGreaterThan(1);
    }
  });

  it("a busca pela pergunta leva à seção (#1126)", async () => {
    render(AnalisesPage);
    expect(screen.queryByTestId("analises-resultados")).toBeNull();
    await fireEvent.input(screen.getByTestId("analises-termo"), { target: { value: "temporarios" } });
    const r = screen.getAllByTestId("analises-resultado");
    expect(r.map((a) => a.dataset.rota)).toContain("/municipio/comparar-redes#efetivos");
    expect(screen.getByTestId("analises-contagem")).toHaveTextContent("com essas palavras");
    await fireEvent.input(screen.getByTestId("analises-termo"), { target: { value: "zzzz" } });
    expect(screen.getByTestId("analises-contagem")).toHaveTextContent("Nenhuma pergunta");
  });
});
