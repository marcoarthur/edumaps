// #1117 (BP-02): o indício de acúmulo na comparação das redes da UF.
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import AcumuloRedes from "./AcumuloRedes.svelte";

const rede = (i, algum) => ({ municipio: `Rede ${i}`, codigo_ibge: String(5100000 + i), porte: "ate_5mil", mes: 12, pessoas: 100, acima_60: algum ? 1 : 0, acima_80: 0, outro_municipio: algum ? algum - 1 : 0, algum, pct_algum: algum });
const R = {
  uf: "MT", ano: 2025, anos: [2026, 2025], porte: null, limite_horas: 60, metodo: "acumulo-v1",
  aviso: "É indício, não irregularidade.", como: "A pessoa conta uma vez por município, escola, função e carga.",
  totais: { pessoas: 2000, acima_60: 18, outro_municipio: 40, algum: 58 },
  redes: [...Array.from({ length: 18 }, (_, i) => rede(i, 18 - i)), rede(99, 0)],
};

describe("AcumuloRedes (#1117)", () => {
  it("a frase, só as redes com indício, as 15 primeiras e o aviso, sem nomes de pessoas", async () => {
    render(AcumuloRedes, { carregar: vi.fn().mockResolvedValue(R) });
    expect(await screen.findByTestId("acumulo-resumo")).toHaveTextContent("Em 2025, das 19 redes municipais de MT com a folha no SIOPE, 18 têm ao menos um profissional com indício de acúmulo");
    expect(screen.getAllByTestId(/^acumulo-\d+$/)).toHaveLength(15);
    expect(screen.queryByTestId("acumulo-5100099")).toBeNull();
    await fireEvent.click(screen.getByTestId("acumulo-todas"));
    expect(screen.getAllByTestId(/^acumulo-\d+$/)).toHaveLength(18);
    expect(screen.getByTestId("acumulo-aviso")).toHaveTextContent("indício, não irregularidade");
    expect(screen.getByTestId("acumulo-como")).toHaveTextContent("O CPF nunca é mostrado");
    expect(screen.getByTestId("baixar-csv-acumulo")).toBeInTheDocument();
  });

  it("troca o ano e diz quando não carrega", async () => {
    const carregar = vi.fn().mockResolvedValue(R);
    const { unmount } = render(AcumuloRedes, { carregar });
    const sel = await screen.findByTestId("acumulo-ano");
    await fireEvent.change(sel, { target: { value: "2026" } });
    expect(carregar).toHaveBeenLastCalledWith(2026);
    unmount();
    render(AcumuloRedes, { carregar: vi.fn().mockRejectedValue(new Error("x")) });
    expect(await screen.findByRole("alert")).toHaveTextContent("Não foi possível carregar o indício de acúmulo das redes.");
  });
});
