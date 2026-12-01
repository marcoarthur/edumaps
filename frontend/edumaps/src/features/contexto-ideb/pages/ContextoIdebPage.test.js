// src/features/contexto-ideb/pages/ContextoIdebPage.test.js
import { describe, it, expect, afterEach, vi } from "vitest";
import { fireEvent, waitFor } from "@testing-library/svelte";
import { render, screen, within } from "@testing-library/svelte";
import ContextoIdebPage from "./ContextoIdebPage.svelte";
import CartaoContextoIdeb from "../components/CartaoContextoIdeb.svelte";

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("../components/__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

const abrir = (q) => { window.history.replaceState({}, "", `/municipio/contexto-ideb${q}`); return render(ContextoIdebPage); };

describe("ContextoIdebPage (#692)", () => {
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem rede no endereço, pede a UF e o município", () => {
    abrir("");
    expect(screen.getByTestId("sem-rede")).toHaveTextContent("Escolha a UF e o município");
  });

  it("a síntese: leitura, avisos, grupos, gráfico e tabela", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    expect(await screen.findByTestId("leitura")).toHaveTextContent("acompanha o território e o perfil dos alunos");
    expect(screen.getByTestId("contagem")).toHaveTextContent("45 escolas municipais com IDEB nesta etapa");
    expect(screen.getByTestId("avisos")).toHaveTextContent("falácia ecológica");
    expect(screen.getByTestId("grupo-territorio")).toBeInTheDocument();
    // a nula tem o ponto vazado; a positiva, cheio
    expect(screen.getByTestId("ponto-pct_doc_licenciatura").getAttribute("fill")).toBe("#ffffff");
    expect(screen.getByTestId("ponto-renda_media").getAttribute("fill")).not.toBe("#ffffff");
    expect(screen.getByTestId("tipo-renda_media")).toHaveTextContent("Positiva, forte · ρ +0,63");
    // o indicador a carregar: sem gráfico, em cinza, na tabela
    expect(screen.queryByTestId("ponto-ird")).toBeNull();
    expect(within(screen.getByTestId("tabela-gestao")).getByText(/dado a carregar/)).toBeInTheDocument();
    expect(window.location.search).toBe("?codigo_ibge=3549904&etapa=anos_finais");
    expect(screen.getByTestId("metodo")).toHaveTextContent("Epifânio");
  });

  it("rede pequena: a frase, sem gráfico", async () => {
    abrir("?codigo_ibge=1100015");
    expect(await screen.findByTestId("leitura")).toHaveTextContent("Rede pequena demais para esta leitura");
    expect(screen.queryByTestId("grupo-territorio")).toBeNull();
  });

  it("rede sem IDEB: a mensagem do 404", async () => {
    abrir("?codigo_ibge=9999999");
    expect(await screen.findByTestId("erro")).toHaveTextContent("não tem escolas municipais com IDEB");
  });

  it("o cartão do perfil da rede: a frase e o link", async () => {
    render(CartaoContextoIdeb, { codigoIbge: "3549904" });
    const c = await screen.findByTestId("cartao-contexto-ideb");
    expect(c.getAttribute("href")).toBe("/municipio/contexto-ideb?codigo_ibge=3549904");
    expect(c).toHaveTextContent("O que pesa no IDEB desta rede");
  });

  it("o cartão some quando a rede não tem IDEB", async () => {
    render(CartaoContextoIdeb, { codigoIbge: "9999999" });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("cartao-contexto-ideb")).toBeNull();
  });

  it("#693: a seção do mapa, o seletor do indicador e o aviso do recorte", async () => {
    abrir("?codigo_ibge=3549904");
    expect(await screen.findByTestId("mapa-rede")).toBeInTheDocument();
    expect(screen.queryByTestId("aviso-recorte")).toBeNull();
    await fireEvent.change(screen.getByTestId("filtro-indicador"), { target: { value: "pct_preta" } });
    await waitFor(() => expect(screen.getByTestId("legenda-setores")).toHaveTextContent("% de pessoas pretas no setor"));
  });

  it("#693: a capital grande, com o recorte dos setores das escolas", async () => {
    abrir("?codigo_ibge=3550308");
    expect(await screen.findByTestId("aviso-recorte")).toHaveTextContent("27.301 setores censitários");
  });

  it("#694: o quadro dos extremos, a frase, o CSV e o imprimir", async () => {
    abrir("?codigo_ibge=3549904&etapa=anos_finais");
    expect(await screen.findByTestId("frase-extremos")).toHaveTextContent("2,5 vezes");
    const q = screen.getByTestId("quadro-extremos");
    expect(q).toHaveTextContent("As 2 de maior IDEB");
    expect(q).toHaveTextContent("EMEF Sebastiana");
    expect(screen.getByTestId("extremo-pct_preta")).toHaveTextContent("−11,0 p.p.");
    const print = vi.spyOn(window, "print").mockImplementation(() => {});
    await fireEvent.click(screen.getByTestId("imprimir-extremos"));
    expect(print).toHaveBeenCalled();
    expect(document.body.classList.contains("imprimindo-extremos")).toBe(true);
    window.dispatchEvent(new Event("afterprint"));
    expect(document.body.classList.contains("imprimindo-extremos")).toBe(false);
    print.mockRestore();
  });

  it("#694: rede com poucas escolas, sem quadro", async () => {
    abrir("?codigo_ibge=1100015");
    expect(await screen.findByTestId("sem-extremos")).toHaveTextContent("São 3 escolas com IDEB");
  });
});
