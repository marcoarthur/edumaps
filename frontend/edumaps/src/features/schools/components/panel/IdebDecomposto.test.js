import { describe, it, expect } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import IdebDecomposto from "./IdebDecomposto.svelte";

const DADOS = {
  versao: "ideb-decomposto-v1",
  fonte: "IDEB e SAEB (INEP), por escola",
  etapas: [
    { etapa: "fundamental_i", rotulo: "anos iniciais", ano: 2023, n: 4.53, p: 0.986353, ideb: 4.5, sem_fluxo: 4.53, perda_fluxo: 0.06,
      caso: "aprendizado", frase: "IDEB de anos iniciais em 2023: 4,5. O fluxo tira só 0,1 ponto.",
      municipio: { escolas: 456, n: 5.67, p: 0.9968, rede: "Municipal" },
      serie: [{ ano: 2019, n: 5.03, p: 0.96, ideb: 4.8 }, { ano: 2023, n: 4.53, p: 0.986353, ideb: 4.5 }],
      frase_serie: "De 2019 a 2023, a escola foi de 5,03 para 4,53 na nota padronizada e de 0,96 para 0,99 no rendimento.",
      semelhantes: [{ id_escola: 35000001, nome: "EMEF Vizinha", n: 5.1, p: 0.99, ideb: 5.0 }] },
    { etapa: "fundamental_ii", rotulo: "anos finais", ano: 2019, n: 3.89, p: 0.937, ideb: 3.6, sem_fluxo: 3.89, perda_fluxo: 0.24,
      caso: "aprendizado", frase: "IDEB de anos finais em 2019: 3,6.", municipio: null, semelhantes: [],
      sem_saeb: { ano: 2023, p: 0.96, frase: "Em 2023 não há o IDEB de anos finais (sem o SAEB da escola): o rendimento foi 0,96." } },
  ],
};

describe("IdebDecomposto (#871)", () => {
  it("por etapa: a frase, N, P e IDEB, a mediana do município e as semelhantes", () => {
    render(IdebDecomposto, { dados: DADOS });
    const [ai, af] = screen.getAllByTestId("ideb-etapa");
    expect(ai).toHaveTextContent("O fluxo tira só 0,1 ponto.");
    const t = within(ai).getByRole("table", { name: "IDEB decomposto, anos iniciais, 2023" });
    expect(within(t).getByRole("rowheader", { name: "Esta escola" }).closest("tr")).toHaveTextContent("4,530,994,5");
    expect(t).toHaveTextContent("Mediana do município (456 escolas)");
    expect(t).toHaveTextContent("EMEF Vizinha (semelhante)");
    expect(ai).toHaveTextContent("O que pesa: o aprendizado. Sem reprovação nem abandono, o IDEB seria 4,5.");
    expect(af).toHaveTextContent("Em 2023 não há o IDEB de anos finais (sem o SAEB da escola)");
    expect(within(af).queryByText(/Mediana do município/)).toBeNull();
    expect(screen.getByText(/Método ideb-decomposto-v1/)).toBeInTheDocument();
    // #881: a série da nota e do rendimento
    const serie = within(ai).getByRole("table", { name: "Série da nota e do rendimento, anos iniciais" });
    expect(within(serie).getByRole("rowheader", { name: "2019" }).closest("tr")).toHaveTextContent("20195,030,964,8");
    expect(within(ai).getByTestId("frase-serie")).toHaveTextContent("de 5,03 para 4,53");
    expect(within(af).queryByTestId("serie-decomposta")).toBeNull();
  });

  it("a etapa sem a decomposição mostra só a frase", () => {
    render(IdebDecomposto, { dados: { ...DADOS, etapas: [{ etapa: "ensino_medio", rotulo: "ensino médio", ano: 2023, ideb: 3.1,
      frase: "IDEB de ensino médio em 2023: 3,1. Sem a nota padronizada ou o rendimento da edição, o IDEB não é decomposto." }] } });
    expect(screen.getByTestId("ideb-etapa")).toHaveTextContent("não é decomposto");
    expect(screen.queryByRole("table")).toBeNull();
  });
});
