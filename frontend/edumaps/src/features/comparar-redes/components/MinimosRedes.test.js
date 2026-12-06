// #770 (DR-01): os mínimos legais de todas as redes da UF, com a marca.
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import MinimosRedes from "./MinimosRedes.svelte";

const MIN = {
  exercicio: 2024, exercicios: [2025, 2024], n_redes: 4, n_declararam: 3, n_abaixo: 1, n_na_margem: 1, margem: 1,
  metodo: "minimos-v3", aviso: "É o que o ente declarou ao Tesouro. Não é a verificação legal.",
  fonte: { nome: "SICONFI (Tesouro Nacional): RREO Anexo 14" },
  redes: [
    { codigo_ibge: "3554102", municipio: "Taubaté", porte: "100_500mil", mde: { pct: 27.4, marca: "cumpre" }, fundeb_70: { pct: 80.73, marca: "cumpre" } },
    { codigo_ibge: "3500105", municipio: "Adamantina", porte: "20_50mil", mde: { pct: 24.1, marca: "abaixo" }, fundeb_70: { pct: 71, marca: "cumpre" } },
    { codigo_ibge: "3500204", municipio: "Adolfo", porte: "ate_5mil", mde: { pct: 25.3, marca: "na_margem" }, fundeb_70: { pct: null, marca: "nao_declarado" } },
    { codigo_ibge: "3500303", municipio: "Aguaí", porte: "20_50mil", mde: { pct: null, marca: "nao_declarado" }, fundeb_70: { pct: null, marca: "nao_declarado" } },
  ],
  n_fora_do_plausivel: 0, faixa_plausivel: { mde: [0, 60], fundeb_70: [0, 150] },
};

describe("MinimosRedes (#770)", () => {
  const nomes = () => within(screen.getByRole("table", { name: "Mínimos legais das redes municipais" }))
    .getAllByRole("rowheader").map((r) => r.querySelector("a").textContent);

  it("a cobertura, a marca de cada rede e o não declarado por último", () => {
    render(MinimosRedes, { minimos: MIN, uf: "SP" });
    expect(screen.getByTestId("minimos-cobertura")).toHaveTextContent(
      /3 de 4 redes municipais de SP declararam o MDE no exercício 2024: 1 abaixo do mínimo e 1 na margem/);
    expect(nomes()).toEqual(["Adamantina", "Adolfo", "Taubaté", "Aguaí"]);   // MDE crescente, não declarado no fim
    const t = screen.getByRole("table", { name: "Mínimos legais das redes municipais" });
    expect(within(t).getByText("Adamantina").closest("tr")).toHaveTextContent("24,1% ✗ abaixo");
    expect(within(t).getByText("Adolfo").closest("tr")).toHaveTextContent("25,3% ⚠️ na margem");
    expect(within(t).getByText("Aguaí").closest("tr")).toHaveTextContent("— não declarado");
    expect(within(t).getByText("Taubaté").closest("a")).toHaveAttribute("href", "/municipio/dinheiro?codigo_ibge=3554102");
    expect(screen.getByText(/Não é a verificação legal/)).toBeInTheDocument();
  });

  it("o filtro só abaixo ou na margem e a troca do exercício", async () => {
    const onAno = vi.fn();
    render(MinimosRedes, { minimos: MIN, uf: "SP", onAno });
    await fireEvent.click(screen.getByTestId("filtro-minimos-atencao"));
    expect(nomes()).toEqual(["Adamantina", "Adolfo"]);
    await fireEvent.change(screen.getByLabelText("Exercício dos mínimos"), { target: { value: "2025" } });
    expect(onAno).toHaveBeenCalledWith(2025);
  });

  it("sem exercício fechado: diz isso, sem tabela", () => {
    render(MinimosRedes, { minimos: { ...MIN, exercicio: null, exercicios: [], redes: [] }, uf: "AC" });
    expect(screen.getByText(/Nenhuma rede de AC tem os mínimos de um exercício fechado carregados/)).toBeInTheDocument();
    expect(screen.queryByRole("table")).not.toBeInTheDocument();
  });

  it("#778: a declaração fora do plausível tem a marca, sai das contagens e vai para o fim", () => {
    const impl = { codigo_ibge: "3503604", municipio: "Arealva", porte: "5_10mil", mde: { pct: 6297270.99, marca: "fora_do_plausivel" },
      fundeb_70: { pct: 5569.93, marca: "fora_do_plausivel" } };
    render(MinimosRedes, { minimos: { ...MIN, n_fora_do_plausivel: 1, redes: [impl, ...MIN.redes] }, uf: "SP" });
    expect(screen.getByTestId("minimos-implausiveis")).toHaveTextContent("1 com declaração fora do plausível, fora das contagens.");
    expect(nomes()[nomes().length - 1]).toBe("Arealva");   // no fim, mesmo com o MDE "maior"
    const t = screen.getByRole("table", { name: "Mínimos legais das redes municipais" });
    expect(within(t).getByText("Arealva").closest("tr")).toHaveTextContent("⚠️ fora do plausível — confira no SICONFI");
  });
});
