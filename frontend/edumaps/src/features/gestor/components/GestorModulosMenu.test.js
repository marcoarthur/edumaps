import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import GestorModulosMenu from "./GestorModulosMenu.svelte";

const grupo = (nome) => screen.getByText(nome, { exact: false, selector: "details:not([data-testid]) > summary" }).closest("details");

describe("GestorModulosMenu", () => {
  it("agrupa os módulos por tema, com o Dinheiro como link direto e o Voltar", async () => {
    const onVoltar = vi.fn();
    render(GestorModulosMenu, { inep: "35000024", onVoltar });
    const nav = screen.getByRole("navigation", { name: "Módulos do gestor" });
    expect(nav).toHaveAttribute("data-tour", "gestor-modulos");
    expect(nav.className).toMatch(/flex-wrap/);
    for (const l of screen.getAllByRole("link", { name: "💰 Dinheiro da escola", hidden: true })) expect(l).toHaveAttribute("href", "/gestor/dinheiro");
    for (const g of ["Comunidade", "Gestão", "Documentos"]) expect(grupo(g)).toBeInTheDocument();
    // os 10 destinos de antes continuam lá (9 nos grupos + o dinheiro)
    // os 11 destinos (+ o Mural, #1010), no menu do desktop e no "Módulos" do celular
    expect(screen.getAllByRole("link", { hidden: true })).toHaveLength(22);
    for (const l of screen.getAllByRole("link", { name: "📋 Pesquisas da comunidade", hidden: true })) expect(l).toHaveAttribute("href", "/gestor/pesquisas?inep=35000024");
    await fireEvent.click(screen.getByRole("button", { name: "← Voltar" }));
    expect(onVoltar).toHaveBeenCalled();
  });

  it("#1010: no celular, um botão Módulos com todos os destinos", () => {
    render(GestorModulosMenu, { inep: "35000024", onVoltar: () => {} });
    const cel = screen.getByTestId("modulos-celular");
    expect(cel.className).toMatch(/sm:hidden/);
    expect(cel.querySelector("summary")).toHaveTextContent("Módulos");
    expect(cel.querySelectorAll("a")).toHaveLength(11);
    expect(cel.querySelector('a[href="/gestor/mural"]')).toBeTruthy();
  });

  it("só um grupo aberto por vez; Esc e clique fora fecham", async () => {
    render(GestorModulosMenu, { inep: "35000024", onVoltar: () => {} });
    const com = grupo("Comunidade");
    const ges = grupo("Gestão");
    com.open = true;
    await fireEvent(com, new Event("toggle"));
    ges.open = true;
    await fireEvent(ges, new Event("toggle"));
    expect(com.open).toBe(false);
    expect(ges.open).toBe(true);
    await fireEvent.keyDown(document, { key: "Escape" });
    expect(ges.open).toBe(false);
    com.open = true;
    await fireEvent(com, new Event("toggle"));
    await fireEvent.click(document.body);
    expect(com.open).toBe(false);
  });

  it("sem INEP, só o Voltar", () => {
    render(GestorModulosMenu, { inep: null, onVoltar: () => {} });
    expect(screen.queryByText("Comunidade", { exact: false })).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "← Voltar" })).toBeInTheDocument();
  });
});
