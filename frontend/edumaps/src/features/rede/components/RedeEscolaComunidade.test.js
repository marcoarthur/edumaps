import { describe, it, expect } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import RedeEscolaComunidade from "./RedeEscolaComunidade.svelte";

// #937 (rodada OF, OF-05)
const ec = (o = {}) => ({
  ano: 2026, valor: 8000, n_escolas: 3, n_menos_tres: 1, n_sem_ponto: 1, associacoes_carregadas: 1, raio_m: 3000,
  escolas: [
    { cod_inep: 3, escola: "EM Sem Ponto", ano: 2026, valor: 2500, associacoes: null, menos_de_tres: 0, sem_ponto: 1 },
    { cod_inep: 2, escola: "EM Rural", ano: 2026, valor: 2500, associacoes: 1, menos_de_tres: 1, sem_ponto: 0 },
    { cod_inep: 1, escola: "EM Centro", ano: 2025, valor: 3000, associacoes: 14, menos_de_tres: 0, sem_ponto: 0 },
  ],
  ...o,
});

describe("RedeEscolaComunidade (#937)", () => {
  it("o resumo, a tabela por escola e as com menos de 3 em destaque, sem indicar associação", async () => {
    render(RedeEscolaComunidade, { props: { ec: ec() } });
    expect(screen.getByTestId("ec-resumo").textContent).toMatch(/3 escolas receberam o PDDE Escola e Comunidade \(até 2026\), R\$\s8\.000,00 no total/);
    expect(screen.getByTestId("ec-resumo").textContent).toMatch(/1 tem menos de 3 associações .* a até 3 km, e 1 não tem localização no cadastro/);
    const linhas = screen.getAllByTestId("ec-linha").map((l) => [...l.children].map((c) => c.textContent.replace(/\s+/g, " ").trim()).join(" "));
    expect(linhas[0]).toMatch(/EM Sem Ponto 2026 R\$\s2\.500,00 sem localização/);
    expect(linhas[1]).toMatch(/EM Rural .* 1 \(menos de 3\)/);
    expect(linhas[2]).toMatch(/EM Centro 2025 R\$\s3\.000,00 14$/);
    expect(screen.getByTestId("rede-escola-comunidade").textContent).toMatch(/Lei 13\.019\/2014/);
    expect(screen.getByTestId("rede-escola-comunidade").textContent).not.toMatch(/recomend/i);
    await fireEvent.click(screen.getByTestId("ec-so-menos"));
    expect(screen.getAllByTestId("ec-linha").length).toBe(2);
  });

  it("sem a carga das associações: só o recebido; sem escola: nada", () => {
    const { unmount } = render(RedeEscolaComunidade, { props: { ec: ec({ associacoes_carregadas: 0 }) } });
    expect(screen.getByTestId("ec-resumo").textContent).not.toMatch(/associações/);
    expect(within(screen.getByTestId("ec-tabela")).getAllByText("—").length).toBe(3);
    expect(screen.queryByTestId("ec-so-menos")).toBeNull();
    unmount();
    render(RedeEscolaComunidade, { props: { ec: { n_escolas: 0, escolas: [] } } });
    expect(screen.queryByTestId("rede-escola-comunidade")).toBeNull();
  });
});
