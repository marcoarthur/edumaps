// #797 (DU-01): o bloco do PDDE retido na comparação de redes.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import PddeRetidoRedes from "./PddeRetidoRedes.svelte";
import { RETIDO } from "../utils/pddeRetido.fixture.js";

describe("PddeRetidoRedes (#797)", () => {
  it("a frase, o país, a lista na ordem do sem pagar com o link e o aviso", async () => {
    render(PddeRetidoRedes, { carregar: vi.fn().mockResolvedValue(RETIDO) });
    expect(await screen.findByTestId("retido-resumo")).toHaveTextContent("Em AM, 3 prefeituras têm 207 escolas municipais");
    expect(screen.getByTestId("retido-pais")).toHaveTextContent("No país: 73 prefeituras");
    const linhas = screen.getAllByTestId(/^retido-\d+$/);
    expect(linhas.map((l) => l.dataset.testid)).toEqual(["retido-1302207", "retido-1300805", "retido-1301951"]);
    expect(screen.getByText("Borba")).toHaveAttribute("href", "/municipio/dinheiro?codigo_ibge=1300805");
    expect(screen.getByTestId("retido-1300805")).toHaveTextContent("134 de 140");
    expect(screen.getByTestId("retido-1300805")).toHaveTextContent("R$ 4.000 (2 esc.)");
    expect(screen.getByTestId("col-uex")).toBeInTheDocument();
    expect(screen.getByTestId("retido-aviso")).toHaveTextContent("pdde-retido-v1");
    expect(screen.getByTestId("baixar-csv-retido")).toBeInTheDocument();
  });

  it("sem nenhuma rede, sem a coluna nem a tabela; com erro, diz", async () => {
    const { unmount } = render(PddeRetidoRedes, { carregar: vi.fn().mockResolvedValue({ ...RETIDO, redes: [], resumo: { prefeituras: 0 } }) });
    expect(await screen.findByTestId("retido-resumo")).toHaveTextContent("nenhuma prefeitura");
    expect(screen.queryByRole("table")).toBeNull();
    unmount();
    render(PddeRetidoRedes, { carregar: vi.fn().mockRejectedValue(new Error("x")) });
    expect(await screen.findByRole("alert")).toHaveTextContent("Não foi possível carregar o PDDE retido das redes.");
  });
});
