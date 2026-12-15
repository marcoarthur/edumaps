// #906 (FU-01): o Fundeb das redes municipais da UF, para a pauta entre municípios.
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import FundebRedes from "./FundebRedes.svelte";
import * as formato from "@/features/ranking-recorte/utils/formato.js";

const F = (o) => ({ valor: null, origem: null, complementacao: null, fonte_complementacao: null, parte_uniao_pct: null,
  complementacao_por_matricula: null, fundeb_por_matricula: null, matriculas: 1000, ...o });
const MIN = {
  exercicio: 2025, redes: [
    { codigo_ibge: "2927408", municipio: "Salvador", porte: "mais_500mil",
      fundeb: F({ valor: 1175065431.86, origem: "base_declarada", complementacao: 295810106.53, fonte_complementacao: "CGU", complementacao_por_matricula: 2216.06, fundeb_por_matricula: 8802.98,
        matriculas: 133486, matriculas_rede: 130000, matriculas_conveniadas: 3486 }) },
    { codigo_ibge: "2922904", municipio: "Novo Horizonte", porte: "10_20mil",
      fundeb: F({ valor: 43439754.78, origem: "base_declarada", complementacao: 27384000, fonte_complementacao: "CGU", complementacao_por_matricula: 10743.21, fundeb_por_matricula: 17041.88 }) },
    { codigo_ibge: "5100201", municipio: "Água Boa", porte: "20_50mil",
      fundeb: F({ valor: 32733058.09, origem: "dca", complementacao: 488975.7, fonte_complementacao: "DCA", parte_uniao_pct: 1.5, complementacao_por_matricula: 120.5, fundeb_por_matricula: 8100 }) },
    { codigo_ibge: "2900108", municipio: "Abaíra", porte: "ate_5mil", fundeb: F({}) },
  ],
  fundeb: { exercicio: 2025, metodo: "minimos-v4", n_redes: 4, n_dca: 1, n_base_declarada: 2, n_sem: 1, n_com_complementacao: 3,
    fonte: "Fundeb: SICONFI. Complementação: DCA ou CGU.",
    precisao: { texto: "Conferido contra a receita realizada (DCA) nos municípios com os dois em 2025: com complementação, deixa de fora, em mediana, 63% dela (64 municípios)." } },
};

describe("FundebRedes (#906)", () => {
  const nomes = () => within(screen.getByRole("table", { name: "O Fundeb das redes municipais" }))
    .getAllByRole("rowheader").map((r) => r.querySelector("a").textContent);

  it("a cobertura, a ordem pela complementação por matrícula e o sem dado por último", () => {
    render(FundebRedes, { minimos: MIN, uf: "BA" });
    expect(screen.getByTestId("fundeb-cobertura")).toHaveTextContent(
      "De 4 redes municipais de BA: 1 com a receita do Fundeb (DCA), 2 com a base dos 70% declarada e 1 sem dado. 3 receberam complementação da União.");
    expect(nomes()).toEqual(["Novo Horizonte", "Salvador", "Água Boa", "Abaíra"]);
    const ssa = screen.getByRole("link", { name: "Salvador" }).closest("tr");
    expect(ssa).toHaveTextContent("base dos 70% declarada");
    expect(within(ssa).getAllByRole("cell")[4]).toHaveTextContent("—");   // sem o DCA, sem a parte da União
    const ab = screen.getByRole("link", { name: "Água Boa" }).closest("tr");
    expect(ab).toHaveTextContent("receita (DCA)");
    expect(ab).toHaveTextContent("1,5%");
    expect(screen.getByRole("link", { name: "Abaíra" }).closest("tr")).not.toHaveTextContent(/R\$\s*0/);
    expect(screen.getByTestId("fundeb-precisao")).toHaveTextContent(/63% dela/);
    // #911 (FR-01): as conveniadas com o município entram no por matrícula
    expect(within(ssa).getByTestId("fundeb-conveniadas")).toHaveTextContent("com 3.486 em conveniadas");
    expect(screen.getAllByTestId("fundeb-conveniadas")).toHaveLength(1);
    expect(screen.getByTestId("fundeb-redes")).toHaveTextContent(/a rede municipal e as conveniadas com o município/);
  });

  it("ordena pela parte da União, busca e baixa o CSV com a origem e o método", async () => {
    const baixar = vi.spyOn(formato, "baixarCsv").mockImplementation(() => {});
    render(FundebRedes, { minimos: MIN, uf: "BA" });
    await fireEvent.click(screen.getByRole("button", { name: "Parte da União no Fundeb" }));
    expect(nomes()[0]).toBe("Água Boa");
    await fireEvent.input(screen.getByLabelText("Buscar município"), { target: { value: "salv" } });
    expect(nomes()).toEqual(["Salvador"]);
    await fireEvent.click(screen.getByRole("button", { name: "Baixar CSV" }));
    const [nome, conteudo] = baixar.mock.calls[0];
    expect(nome).toBe("fundeb-BA-2025.csv");
    expect(conteudo).toMatch(/Salvador/);
    expect(conteudo).toMatch(/base dos 70% declarada/);
    expect(conteudo).toMatch(/Método minimos-v4/);
    expect(conteudo).toMatch(/Delas, das conveniadas com o município/);
    expect(conteudo).toMatch(/133486;130000;3486/);
  });

  it("sem o bloco do Fundeb, nada", () => {
    render(FundebRedes, { minimos: { ...MIN, fundeb: undefined }, uf: "BA" });
    expect(screen.queryByTestId("fundeb-redes")).not.toBeInTheDocument();
  });
});
