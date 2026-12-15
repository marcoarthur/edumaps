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

describe("MinimosLegais: o Fundeb inteiro (#901)", () => {
  it("sem o DCA, a base dos 70% declarada, com a precisão e a versão (#905)", () => {
    const precisao = { exercicio: 2025, texto: "Conferido contra a receita realizada (DCA) nos municípios com os dois em 2025: sem complementação da União, a base declarada bate com a receita do Fundeb (até 2%) em 3 de 3; com complementação, deixa de fora, em mediana, 63% dela (64 municípios)." };
    const fundeb = { exercicio: 2025, receita: 1175065431.86, calculada: true, complementacao: 295810106.53, fonte_complementacao: "CGU", metodo: "minimos-v4", precisao,
      fonte: "Calculado do declarado ao Tesouro (RREO Anexo 14): R$ 1.098.333.659,16 aplicados na remuneração são 93,47% do Fundeb.",
      frase: "A base dos 70% do Fundeb que o município declarou para 2025: R$ 1.175.065.431,86. A complementação da União do ano foi de R$ 295.810.106,53, e a base declarada pode não incluir toda ela." };
    render(MinimosLegais, { m: { ...M, fundeb }, nome: "Salvador" });
    const b = screen.getByTestId("minimos-fundeb");
    expect(b).toHaveTextContent(fundeb.frase);
    expect(b).toHaveTextContent(/o número é a base dos 70% que o ente declarou/);
    expect(b).toHaveTextContent("Método minimos-v4.");
    expect(screen.getByTestId("minimos-fundeb-precisao")).toHaveTextContent(precisao.texto);
    expect(b).toHaveTextContent("A complementação da União é parte do Fundeb, não o Fundeb inteiro.");
    expect(b).toHaveTextContent(/Complementação: repasses da União \(CGU/);
  });

  it("com a receita carregada, sem a marca de cálculo; sem o bloco, nada", () => {
    const fundeb = { exercicio: 2024, receita: 32733058.09, calculada: false, complementacao: 488975.7, fonte_complementacao: "DCA",
      fonte: "SICONFI (Tesouro Nacional), DCA, Anexo I-C", frase: "O Fundeb de 2024: R$ 32.733.058,09, dos quais R$ 488.975,70 de complementação da União." };
    const { unmount } = render(MinimosLegais, { m: { ...M, fundeb }, nome: "X" });
    const b = screen.getByTestId("minimos-fundeb");
    expect(b).not.toHaveTextContent(/não está carregada/);
    expect(screen.queryByTestId("minimos-fundeb-precisao")).not.toBeInTheDocument();
    expect(b).not.toHaveTextContent(/CGU/);
    unmount();
    render(MinimosLegais, { m: M, nome: "Y" });
    expect(screen.queryByTestId("minimos-fundeb")).not.toBeInTheDocument();
  });
});
