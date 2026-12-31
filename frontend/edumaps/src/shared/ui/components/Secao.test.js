// #1126 (D-BA-2): a seção recolhida abre pelo link (#id).
import { describe, it, expect, afterEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { createRawSnippet } from "svelte";
import Secao from "./Secao.svelte";

const corpo = createRawSnippet(() => ({ render: () => "<p data-testid='corpo'>dentro</p>" }));

describe("Secao (#1126)", () => {
  afterEach(() => window.history.replaceState(null, "", "/"));
  it("recolhida, fica fechada sem o hash", () => {
    render(Secao, { id: "efetivos", titulo: "Os efetivos", recolhivel: true, aberta: false, children: corpo });
    expect(screen.queryByTestId("corpo")).toBeNull();
  });
  it("abre com o #id do link", async () => {
    window.history.replaceState(null, "", "/x#efetivos");
    render(Secao, { id: "efetivos", titulo: "Os efetivos", recolhivel: true, aberta: false, children: corpo });
    expect(await screen.findByTestId("corpo")).toBeInTheDocument();
  });
  it("abre quando o hash muda na mesma página", async () => {
    render(Secao, { id: "pdde", titulo: "O PDDE", recolhivel: true, aberta: false, children: corpo });
    window.history.replaceState(null, "", "/x#pdde");
    window.dispatchEvent(new HashChangeEvent("hashchange"));
    expect(await screen.findByTestId("corpo")).toBeInTheDocument();
  });
});
