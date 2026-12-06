// #778 (DS-01): a declaração fora do plausível não vira "cumpre" nem "abaixo".
import { describe, it, expect } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import MinimosLegais from "./MinimosLegais.svelte";

const M = {
  exercicio: 2025, bimestre: 6, fechado: true, algum_declarado: true, margem: 1, metodo: "minimos-v3",
  aviso: "É o que o ente declarou ao Tesouro. Não é a verificação legal.", fonte: { nome: "SICONFI" },
  indicadores: [
    { indicador: "mde", nome: "Manutenção e desenvolvimento do ensino (MDE)", minimo_legal: 25, base: "das receitas de impostos",
      pct_aplicado: 27.4, declarado: true, alerta: null, fora_do_plausivel: false, faixa_plausivel: [0, 60] },
    { indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", minimo_legal: 70, base: "do Fundeb",
      pct_aplicado: 5569.93, declarado: true, alerta: null, fora_do_plausivel: true, faixa_plausivel: [0, 150] },
  ],
  alertas: [], na_margem: [],
  fora_do_plausivel: [{ indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", pct_aplicado: 5569.93, faixa: [0, 150] }],
  serie: [
    { indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", minimo_legal: 70, anos: [
      { exercicio: 2024, bimestre: 6, fechado: true, pct_aplicado: 82, margem: 12, na_margem: false, abaixo: false, fora_do_plausivel: false },
      { exercicio: 2025, bimestre: 6, fechado: true, pct_aplicado: 5569.93, margem: null, na_margem: false, abaixo: false, fora_do_plausivel: true }] },
  ],
};

describe("MinimosLegais (#778)", () => {
  it("a declaração fora do plausível tem a marca, o aviso com a faixa e não vira cumpre", () => {
    render(MinimosLegais, { m: M, nome: "Arealva" });
    const aviso = screen.getByRole("list", { name: "Declarações fora do plausível de Arealva" });
    expect(aviso).toHaveTextContent(/Fundeb na remuneração dos profissionais da educação declarado em 5\.569,93%, fora da faixa de 0% a 150%/);
    const t = screen.getByRole("table", { name: "Mínimos legais da educação de Arealva" });
    const linha = within(t).getByText("Fundeb na remuneração dos profissionais da educação").closest("tr");
    expect(within(linha).getByTestId("fora-plausivel")).toHaveTextContent("Fora do plausível — confira no SICONFI");
    expect(linha).not.toHaveTextContent("Cumpre");
    const serie = screen.getByRole("table", { name: "Mínimos legais de Arealva por exercício" });
    expect(serie).toHaveTextContent("fora do plausível");
  });
});
