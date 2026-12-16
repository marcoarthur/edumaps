import { describe, it, expect, vi } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import EscolasPorCaso from "./EscolasPorCaso.svelte";
import { DECOMPOSTO_SJC, DECOMPOSTO_SJC_OFICIAL } from "../mocks/fixtures.js";
import { tabelaEscolasRede, tabelaRedes, nomeCsvRedes } from "../utils/idebDecomposto.js";
import { FLUXO_REDES } from "../mocks/fixtures.js";

describe("EscolasPorCaso (#880/#881)", () => {
  it("a frase, as escolas por caso, a lista e a série com as escolas por edição", async () => {
    const onBaixar = vi.fn();
    render(EscolasPorCaso, { dados: DECOMPOSTO_SJC, onBaixar });
    expect(screen.getByTestId("frase-rede-caso")).toHaveTextContent("tira 0,3 ponto ou mais em 2");
    expect(screen.getByTestId("contagem-fluxo")).toHaveTextContent("1 o fluxo pesa");
    expect(screen.getByTestId("contagem-os_dois")).toHaveTextContent("1 os dois pesam");
    expect(screen.getByTestId("contagem-aprendizado")).toHaveTextContent("2 o aprendizado pesa");
    expect(screen.getByTestId("sem-decompor")).toHaveTextContent("1 sem a nota do SAEB");
    const t = screen.getByRole("table", { name: "Escolas da rede, IDEB decomposto, 2023" });
    const linha = within(t).getByRole("rowheader", { name: "EMEF Rio Acima" }).closest("tr");
    expect(linha).toHaveTextContent("5,000,864,30,7os dois pesam");
    expect(within(t).getByRole("link", { name: "EMEF Rio Acima" })).toHaveAttribute("href", "/escola/panel?inep=35000101");
    const serie = screen.getByRole("table", { name: "Série da rede, medianas" });
    expect(within(serie).getByRole("rowheader", { name: "2019" }).closest("tr")).toHaveTextContent("2019305,400,914,9");
    expect(screen.getByTestId("aviso-serie")).toHaveTextContent("de 4 a 30");
    expect(screen.getByText("A série da rede: a escola mediana")).toBeInTheDocument();
    expect(screen.getByTestId("fonte-serie")).toHaveTextContent("o INEP não divulga esta rede");
    await fireEvent.click(screen.getByTestId("baixar-caso"));
    expect(onBaixar).toHaveBeenCalled();
  });

  it("#928: a série oficial da rede, sem a contagem de escolas nem o aviso", () => {
    render(EscolasPorCaso, { dados: DECOMPOSTO_SJC_OFICIAL });
    expect(screen.getByText("A série da rede: o IDEB do INEP")).toBeInTheDocument();
    const serie = screen.getByRole("table", { name: "Série da rede, INEP" });
    expect(within(serie).queryByRole("columnheader", { name: "Escolas" })).toBeNull();
    expect(within(serie).getByRole("rowheader", { name: "2019" }).closest("tr")).toHaveTextContent("20195,310,945,0");
    expect(screen.getByTestId("frase-serie")).toHaveTextContent("a rede municipal foi de 5,31 para 5,62");
    expect(screen.queryByTestId("aviso-serie")).toBeNull();
    expect(screen.getByTestId("fonte-serie")).toHaveTextContent("IDEB da rede (INEP)");
  });

  it("os CSV: as escolas da rede e as redes", () => {
    const e = tabelaEscolasRede(DECOMPOSTO_SJC);
    expect(e.cabecalho).toContain("fluxo_tira");
    expect(e.linhas[0]).toEqual([35000101, "EMEF Rio Acima", 2023, 5.0, 0.86, 4.3, 0.7, "os_dois", "ideb-decomposto-v2"]);
    const r = tabelaRedes(FLUXO_REDES);
    expect(r.linhas[0].slice(0, 6)).toEqual(["1505007", "Oeiras do Pará", "PA", 2023, 17, 1.58]);
    expect(nomeCsvRedes(FLUXO_REDES)).toBe("ideb-fluxo-redes-anos_finais-BR-2023-ideb-decomposto-v2.csv");
  });
});
