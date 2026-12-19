import { render, screen, fireEvent } from "@testing-library/svelte";
import { describe, it, expect, vi } from "vitest";

const { iniciar } = vi.hoisted(() => ({ iniciar: vi.fn() }));
vi.mock("@/shared/tour", () => ({ tourManager: { iniciar } }));

import HomePage from "./HomePage.svelte";

describe("HomePage (#1014)", () => {
  it("pergunta o que a pessoa quer saber", () => {
    render(HomePage);
    expect(screen.getByRole("heading", { level: 1 })).toHaveTextContent("O que você quer saber sobre a escola pública?");
  });

  it("uma entrada por público, com a pergunta e o destino", () => {
    render(HomePage);
    const esperado = [
      ["Conhecer uma escola", "Buscar a escola", "/escola/search"],
      ["Minha escola", "Entrar no painel da escola", "/gestor"],
      ["Minha rede", "Entrar no painel da rede", "/rede"],
      ["Fiscalizar", "Comparar as redes da UF", "/municipio/comparar-redes"],
      ["Pesquisar dados", "Baixar a base de análise", "/base-analise"],
    ];
    expect(screen.getAllByRole("heading", { level: 2 }).map((h) => h.textContent)).toEqual(esperado.map((e) => e[0]));
    for (const [, acao, href] of esperado) {
      expect(screen.getByRole("link", { name: acao })).toHaveAttribute("href", href);
    }
    expect(screen.getByRole("link", { name: "Ver as análises" })).toHaveAttribute("href", "/analises");
    expect(screen.getByRole("link", { name: "De onde vêm os números" })).toHaveAttribute("href", "/fontes");
  });

  it("o tour é um convite: abre só pelo botão", async () => {
    render(HomePage);
    expect(iniciar).not.toHaveBeenCalled();
    await fireEvent.click(screen.getByTestId("iniciar-tour"));
    expect(iniciar).toHaveBeenCalledWith("primeiro-acesso");
  });
});
