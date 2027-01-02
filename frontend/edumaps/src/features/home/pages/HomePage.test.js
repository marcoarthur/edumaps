import { render, screen, fireEvent } from "@testing-library/svelte";
import { describe, it, expect, vi } from "vitest";

const { iniciar, navigate } = vi.hoisted(() => ({ iniciar: vi.fn(), navigate: vi.fn() }));
vi.mock("@/shared/tour", () => ({ tourManager: { iniciar } }));
vi.mock("@/app/router.svelte.js", () => ({ router: { navigate } }));
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";

import HomePage from "./HomePage.svelte";

describe("HomePage (#1014)", () => {
  it("pergunta o que a pessoa quer saber", () => {
    render(HomePage);
    expect(screen.getByRole("heading", { level: 1 })).toHaveTextContent("O que você quer saber sobre a escola pública?");
  });

  it("uma entrada por público, com a pergunta e o destino", () => {
    render(HomePage);
    const esperado = [
      ["Conhecer uma escola", "Ou buscar no mapa, com filtros", "/escola/search"],
      ["Minha escola", "Entrar no painel da escola", "/gestor"],
      ["Minha rede", "Entrar no painel da rede", "/rede"],
      ["Fiscalizar", "Comparar as redes da UF", "/municipio/comparar-redes"],
      ["Pesquisar e atuar", "Baixar a base de análise", "/base-analise"],
    ];
    expect(screen.getAllByRole("heading", { level: 2 }).map((h) => h.textContent)).toEqual(esperado.map((e) => e[0]));
    for (const [, acao, href] of esperado) {
      expect(screen.getByRole("link", { name: acao })).toHaveAttribute("href", href);
    }
    expect(screen.getByRole("link", { name: "Ver as análises" })).toHaveAttribute("href", "/analises");
    // #1183: criar a conta (HI-02), a rede sem conta (HI-03), onde atuar (HI-04)
    expect(screen.getByRole("link", { name: "Criar a conta da escola" })).toHaveAttribute("href", "/gestor?modo=cadastro");
    expect(screen.getByRole("link", { name: "Ver a rede do município sem conta" })).toHaveAttribute("href", "/municipio/compare");
    expect(screen.getByTestId("nota-rede")).toHaveTextContent("A conta da rede é aberta pela administração do EduMaps.");
    expect(screen.getByRole("link", { name: "Onde as redes mais precisam (o mapa da UF)" })).toHaveAttribute("href", "/uf/mapa");
    expect(screen.getByTestId("publico-pesquisar")).toHaveTextContent("Universidades, institutos e o terceiro setor");
    expect(screen.getByRole("link", { name: "De onde vêm os números" })).toHaveAttribute("href", "/fontes");
  });

  it("o tour é um convite: abre só pelo botão", async () => {
    render(HomePage);
    expect(iniciar).not.toHaveBeenCalled();
    await fireEvent.click(screen.getByTestId("iniciar-tour"));
    expect(iniciar).toHaveBeenCalledWith("primeiro-acesso");
  });

  it("#1183: procura a escola pelo nome e abre o painel público", async () => {
    server.use(http.get("/api/school/suggestions", () => HttpResponse.json([
      { id: 11000040, nome: "EMEF Paulo Freire", municipio: "Porto Velho", uf: "RO", rede: "municipal", situacao: "em_atividade", ano_censo: 2025 },
      { id: 1100004, nome: "EMEF Paulo Freire II", municipio: "Bom Jesus", uf: "PI", rede: "municipal", situacao: "extinta", ano_censo: 2025 },
    ])));
    render(HomePage);
    await fireEvent.input(screen.getByRole("combobox"), { target: { value: "Paulo Freire" } });
    expect(await screen.findByRole("option", { name: /EMEF Paulo Freire II .*extinta/ })).toBeInTheDocument();
    const opcao = screen.getByRole("option", { name: /EMEF Paulo Freire · Porto Velho \(RO\) · rede municipal/ });
    await fireEvent.mouseDown(opcao);
    await fireEvent.click(opcao);
    expect(navigate).toHaveBeenCalledWith("/escola/panel?inep=11000040");
  });
});
