import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { flushSync } from "svelte";
import NavPrincipal from "./NavPrincipal.svelte";
import { router } from "./router.svelte.js";

const LINKS = [
  { to: "/", label: "Home" },
  { to: "/escola/search", label: "Busca Escola", tour: "menu-busca" },
  { to: "/analises", label: "Análises", tour: "menu-analises", tambem: ["/cluster/geotag", "/uf/mapa"] },
  { to: "/chat/censo", label: "Assistente do Censo", tour: "menu-assistente" },
  { to: "/config", label: "Configurações" },
  { to: "/admin", label: "Administração" },
  { to: "/gestor", label: "Gestor", tour: "menu-gestor" },
];

describe("NavPrincipal (#734)", () => {
  beforeEach(() => window.history.pushState({}, "", "/"));

  it("os links em linha (lg) com data-tour e rótulo numa linha só; o ☰ é o alvo do tour no celular", () => {
    render(NavPrincipal, { links: LINKS });
    const nav = screen.getByRole("navigation", { name: "Principal" });
    const linha = nav.querySelector("div.lg\\:flex");
    expect(linha.className).toMatch(/hidden lg:flex/);
    const busca = within(linha).getByRole("link", { name: "Busca Escola" });
    expect(busca).toHaveAttribute("data-tour", "menu-busca");
    expect(busca.className).toMatch(/whitespace-nowrap/);
    const botao = screen.getByRole("button", { name: "Abrir menu" });
    expect(botao).toHaveAttribute("data-tour", "menu-celular");
    expect(botao.className).toMatch(/lg:hidden/);
    // a lista do celular não repete o data-tour (o querySelector do tour acharia o primeiro)
    expect(nav.querySelectorAll('[data-tour="menu-busca"]')).toHaveLength(1);
  });

  it("o ☰ abre e fecha a lista; Esc fecha e devolve o foco", async () => {
    render(NavPrincipal, { links: LINKS });
    const lista = document.getElementById("menu-principal");
    const botao = screen.getByRole("button", { name: "Abrir menu" });
    expect(lista.className).toMatch(/\bhidden\b/);
    await fireEvent.click(botao);
    expect(botao).toHaveAttribute("aria-expanded", "true");
    expect(botao).toHaveAttribute("aria-controls", "menu-principal");
    expect(lista.className).not.toMatch(/(^|\s)hidden(\s|$)/);
    expect(within(lista).getAllByRole("link")).toHaveLength(7);
    await fireEvent.keyDown(document, { key: "Escape" });
    expect(botao).toHaveAttribute("aria-expanded", "false");
    expect(document.activeElement).toBe(botao);
  });

  it("clique fora e navegar fecham", async () => {
    render(NavPrincipal, { links: LINKS });
    const botao = screen.getByRole("button", { name: "Abrir menu" });
    await fireEvent.click(botao);
    await fireEvent.click(document.body);
    expect(botao).toHaveAttribute("aria-expanded", "false");
    await fireEvent.click(botao);
    router.navigate("/escola/search");
    flushSync();
    expect(botao).toHaveAttribute("aria-expanded", "false");
  });

  it("marca a página atual e mostra o que vier na lista (ex.: Rede)", () => {
    window.history.pushState({}, "", "/rede");
    router.navigate("/rede");
    render(NavPrincipal, { links: [...LINKS, { to: "/rede", label: "Rede" }] });
    const lista = document.getElementById("menu-principal");
    expect(within(lista).getByRole("link", { name: "Rede" })).toHaveAttribute("aria-current", "page");
  });

  it("#829: \"Análises\" fica marcado dentro de uma análise do catálogo", () => {
    window.history.pushState({}, "", "/uf/mapa");
    router.navigate("/uf/mapa");
    render(NavPrincipal, { links: LINKS });
    const lista = document.getElementById("menu-principal");
    expect(within(lista).getByRole("link", { name: "Análises" })).toHaveAttribute("aria-current", "page");
    expect(within(lista).getByRole("link", { name: "Busca Escola" })).not.toHaveAttribute("aria-current");
  });
});
