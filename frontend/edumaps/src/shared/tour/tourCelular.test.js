import { describe, it, expect, afterEach, vi } from "vitest";
import { telaEstreita } from "./tourManager.svelte.js";
import primeiroAcesso from "./tours/primeiroAcesso.js";

describe("tour no celular (#734)", () => {
  afterEach(() => vi.unstubAllGlobals());

  it("os passos do menu apontam para o ☰ e ganham a frase do menu", () => {
    const menu = primeiroAcesso.passos.filter((p) => ["menu-busca", "menu-analises", "menu-assistente", "menu-gestor"].includes(p.alvo));
    expect(menu).toHaveLength(4);
    for (const p of menu) {
      expect(p.alvoCelular).toBe("menu-celular");
      expect(p.textoCelular).toBe(`${p.texto} No celular, fica no menu ☰, no topo da página.`);
      expect(p).not.toHaveProperty("noMenu");
    }
    const ajuda = primeiroAcesso.passos.find((p) => p.alvo === "menu-ajuda");
    expect(ajuda.alvoCelular).toBeUndefined();
  });

  it("telaEstreita segue o breakpoint lg e não quebra sem matchMedia", () => {
    vi.stubGlobal("matchMedia", (q) => ({ matches: q === "(max-width: 1023.98px)" }));
    expect(telaEstreita()).toBe(true);
    vi.stubGlobal("matchMedia", () => ({ matches: false }));
    expect(telaEstreita()).toBe(false);
    vi.stubGlobal("matchMedia", undefined);
    expect(telaEstreita()).toBe(false);
  });
});
