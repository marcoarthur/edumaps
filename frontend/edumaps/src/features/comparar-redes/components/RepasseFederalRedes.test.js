// #723: o repasse federal por aluno de todas as redes da UF, com a Amazônia Legal.
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import RepasseFederalRedes from "./RepasseFederalRedes.svelte";

const REP = {
  ano: 2025, anos: [2025, 2024], ano_censo: 2025, amazonia_legal_edicao: 2024, fonte: "CGU; Censo; IBGE", min_redes_mediana: 3,
  denominador: "Matrículas da rede municipal no Censo Escolar, sem as creches e pré-escolas conveniadas.",
  amazonia_por_porte: [
    { porte: "100_500mil", dentro: { n: 8, repasse_por_aluno: 6747, complementacao_fundeb_por_aluno: 6100 }, fora: { n: 2, repasse_por_aluno: null, complementacao_fundeb_por_aluno: null } },
  ],
  medianas_porte: {},
  texto_lacuna: "Sem repasse registrado no Portal da Transparência neste ano. A causa mais comum é a suspensão do repasse pelo FNDE.",
  lacunas: [
    { codigo_ibge: "2105302", municipio: "Imperatriz", programa: "PNAE", rotulo: "Alimentação escolar (PNAE)", acao: "00PI", ano: 2024 },
    { codigo_ibge: "2111300", municipio: "São Luís", programa: "PNATE", rotulo: "Transporte escolar (PNATE)", acao: "0969", ano: 2024 },
  ],
  redes: [
    { codigo_ibge: "2111300", municipio: "São Luís", porte: "mais_500mil", matriculas: 100000, amazonia_legal: true,
      repasse_total: 1e8, repasse_por_aluno: 1000, repasse_vs_mediana_porte: 10, complementacao_fundeb_por_aluno: 600, folha_por_aluno: null },
    { codigo_ibge: "2105302", municipio: "Imperatriz", porte: "100_500mil", matriculas: 40000, amazonia_legal: true,
      repasse_total: 2e7, repasse_por_aluno: 500, repasse_vs_mediana_porte: -5, complementacao_fundeb_por_aluno: 300, folha_por_aluno: 7000 },
    { codigo_ibge: "2101400", municipio: "Balsas", porte: "50_100mil", matriculas: 20000, amazonia_legal: false,
      repasse_total: null, repasse_por_aluno: null, repasse_vs_mediana_porte: null, complementacao_fundeb_por_aluno: null, folha_por_aluno: null },
  ],
};

describe("RepasseFederalRedes (#723)", () => {
  const nomes = () => within(screen.getByRole("table", { name: /Repasse federal por aluno/ })).getAllByRole("rowheader").map((r) => r.textContent.replace(/\s+/g, " ").trim());

  it("todas as redes, ordenadas pelo repasse, com a marca e o — sem folha", () => {
    render(RepasseFederalRedes, { repasse: REP, uf: "MA" });
    expect(nomes()[0]).toMatch(/^São Luís 🌳/);
    expect(nomes()[2]).toMatch(/^Balsas(?! 🌳)/);
    const t = screen.getByRole("table", { name: /Repasse federal por aluno/ });
    expect(t).toHaveTextContent("R$ 1.000");
    expect(t).toHaveTextContent("R$ 7.000");
    expect(screen.getByText(/2 na Amazônia Legal/)).toBeInTheDocument();
    expect(screen.getByText(/edição 2024/)).toBeInTheDocument();
  });

  it("o filtro da Amazônia Legal", async () => {
    render(RepasseFederalRedes, { repasse: REP, uf: "MA" });
    await fireEvent.change(screen.getByTestId("filtro-amazonia"), { target: { value: "fora" } });
    expect(nomes()).toHaveLength(1);
    expect(nomes()[0]).toMatch(/^Balsas/);
    await fireEvent.change(screen.getByTestId("filtro-amazonia"), { target: { value: "dentro" } });
    expect(nomes()).toHaveLength(2);
  });

  it("#747: dentro × fora da Amazônia Legal e o denominador", () => {
    render(RepasseFederalRedes, { repasse: REP, uf: "MA" });
    const t = screen.getByRole("table", { name: "Repasse por aluno dentro e fora da Amazônia Legal" });
    expect(t).toHaveTextContent("R$ 6.747");
    expect(t).toHaveTextContent("poucas redes");
    expect(screen.getByTestId("denominador")).toHaveTextContent(/sem as creches e pré-escolas conveniadas/);
  });

  it("sem os dois lados, sem o quadro", () => {
    render(RepasseFederalRedes, { repasse: { ...REP, amazonia_por_porte: [] }, uf: "SP" });
    expect(screen.queryByRole("table", { name: /dentro e fora da Amazônia Legal/ })).not.toBeInTheDocument();
  });

  it("o ano do repasse avisa a página", async () => {
    const onAno = vi.fn();
    render(RepasseFederalRedes, { repasse: REP, uf: "MA", onAno });
    await fireEvent.change(screen.getByLabelText("Ano do repasse"), { target: { value: "2024" } });
    expect(onAno).toHaveBeenCalledWith(2024);
  });

  it("#772: os programas sem registro num ano, com o filtro e o link", async () => {
    render(RepasseFederalRedes, { repasse: REP, uf: "MA" });
    const bloco = screen.getByTestId("lacunas-uf");
    expect(bloco).toHaveTextContent("Programas sem registro num ano (2)");
    expect(bloco).toHaveTextContent(/A causa mais comum é a suspensão do repasse pelo FNDE/);
    const t = within(bloco).getByRole("table", { name: "Programas sem registro num ano" });
    expect(within(t).getByText("Imperatriz").closest("tr")).toHaveTextContent("Alimentação escolar (PNAE)2024");
    expect(within(t).getByText("Imperatriz")).toHaveAttribute("href", "/municipio/dinheiro?codigo_ibge=2105302");
    await fireEvent.change(within(bloco).getByLabelText("Programa sem registro"), { target: { value: "PNATE" } });
    expect(within(t).queryByText("Imperatriz")).not.toBeInTheDocument();
    expect(within(t).getByText("São Luís")).toBeInTheDocument();
  });

  it("#772: sem lacuna, diz isso", () => {
    render(RepasseFederalRedes, { repasse: { ...REP, lacunas: [] }, uf: "MA" });
    expect(screen.getByText("Nenhum programa contínuo sem registro nos anos carregados.")).toBeInTheDocument();
  });
});
