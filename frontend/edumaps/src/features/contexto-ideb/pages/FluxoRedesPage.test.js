import { describe, it, expect } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import FluxoRedesPage from "./FluxoRedesPage.svelte";

describe("FluxoRedesPage (#882)", () => {
  it("as redes pelo quanto o fluxo tira, com a frase, o aviso e o link para o contexto da rede", async () => {
    window.history.replaceState(null, "", "/ideb/fluxo-redes");
    render(FluxoRedesPage);
    expect(await screen.findByTestId("frase-fluxo-redes")).toHaveTextContent("em 1 das 2 redes municipais do país");
    expect(screen.getByTestId("aviso-fluxo-redes")).toHaveTextContent("não uma nota das redes");
    const t = screen.getByRole("table", { name: /pelo quanto o fluxo tira do IDEB, 2023/ });
    const oeiras = within(t).getByRole("link", { name: "Oeiras do Pará (PA)" });
    expect(oeiras).toHaveAttribute("href", "/municipio/contexto-ideb?codigo_ibge=1505007&etapa=anos_finais");
    expect(oeiras.closest("tr")).toHaveTextContent("171,58173,900,552,2");
    expect(screen.getByTestId("baixar-fluxo-redes")).toBeInTheDocument();
  });

  it("a UF filtra e vai para o endereço", async () => {
    window.history.replaceState(null, "", "/ideb/fluxo-redes?uf=SP");
    render(FluxoRedesPage);
    const t = await screen.findByRole("table");
    expect(within(t).queryByText(/Oeiras/)).toBeNull();
    expect(within(t).getByText("Taubaté (SP)")).toBeInTheDocument();
    await fireEvent.change(screen.getByTestId("etapa-fluxo"), { target: { value: "anos_iniciais" } });
    expect(window.location.search).toBe("?uf=SP&etapa=anos_iniciais");
  });
});
