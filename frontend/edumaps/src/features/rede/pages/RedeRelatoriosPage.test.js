// src/features/rede/pages/RedeRelatoriosPage.test.js
// #1092 (RT-03): os relatórios do território pela conta da rede — a página do
// gestor no modo rede: sem o nível escola, o recorte no município do vínculo
// (com a escolha entre os vínculos), a EDA sem "Minha escola" e os salvos da
// conta.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import {
  resetRelatoriosMockState,
  getPedidosRelatorioMock,
  semearSalvosMock,
  configurarRelatoriosMock,
} from "@/features/gestor/mocks/relatoriosHandlers.js";
import { RELATORIO_EDA_FIXTURE } from "@/features/gestor/mocks/relatoriosFixtures.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeRelatoriosPage from "./RedeRelatoriosPage.svelte";
import RedeRelatoriosSalvosPage from "./RedeRelatoriosSalvosPage.svelte";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default;
  return { BarChartGrouped: stub, LineChart: stub, RadarChart: stub, DonutChart: stub };
});

async function ate(cond, limite = 2000) {
  const inicio = Date.now();
  while (!cond()) {
    if (Date.now() - inicio > limite) throw new Error("condição não atingida");
    await new Promise((r) => setTimeout(r, 5));
  }
}

describe("RedeRelatoriosPage (#1092)", () => {
  beforeEach(() => {
    resetRelatoriosMockState();
    window.localStorage.clear();
    setSessaoToken(REDE_TOKEN);
    setApiToken(REDE_TOKEN);
  });
  afterEach(() => {
    setApiToken(null);
    window.history.replaceState({}, "", "/");
  });

  it("sem o nível escola, com o município da rede e os links da rede", async () => {
    render(RedeRelatoriosPage);
    await screen.findByTestId("relatorio-form");
    const niveis = within(screen.getByRole("radiogroup", { name: "Nível do recorte" }))
      .getAllByRole("radio")
      .map((r) => r.value);
    expect(niveis).not.toContain("escola");
    expect(niveis).toContain("municipio");
    expect(screen.getByText(/Da minha rede/)).toBeInTheDocument();
    expect(screen.queryByText(/Da minha escola/)).toBeNull();
    expect(screen.getByRole("link", { name: "Meus relatórios" })).toHaveAttribute("href", "/rede/relatorios/salvos");
    expect(screen.getByRole("link", { name: "← Rede" })).toHaveAttribute("href", "/rede");
  });

  it("gera a EDA do município escolhido entre os vínculos", async () => {
    configurarRelatoriosMock({ consultasAteFim: 1 });
    render(RedeRelatoriosPage);
    await screen.findByTestId("relatorio-form");
    await fireEvent.click(screen.getByRole("radio", { name: /EDA do município/ }));
    const capitulos = within(await screen.findByTestId("capitulos")).getAllByRole("listitem").map((li) => li.textContent);
    expect(capitulos).not.toContain("Minha escola no município"); // é da escola do gestor
    expect(capitulos).toContain("Redes de ensino");
    const sel = await screen.findByTestId("vinculo-municipio");
    expect([...sel.options].map((o) => o.textContent)).toEqual(["Porto Velho (RO)", "Ji-Paraná (RO)"]);
    await fireEvent.change(sel, { target: { value: "1100122" } });
    await fireEvent.click(screen.getByRole("button", { name: "Gerar relatório" }));
    await ate(() => getPedidosRelatorioMock().length === 1);
    const [pedido] = getPedidosRelatorioMock();
    expect(pedido.assistente).toBe("eda_municipio");
    expect(pedido.geotag).toEqual({ nivel: "municipio", codigo: "1100122" });

    // o relatório pronto é salvo, e o aviso leva aos salvos da rede
    const salvar = await screen.findByRole("button", { name: "Salvar relatório" }, { timeout: 5000 });
    await fireEvent.click(salvar);
    expect(await screen.findByRole("link", { name: "Ver meus relatórios" })).toHaveAttribute("href", "/rede/relatorios/salvos");
  }, 10_000);

  it("os salvos da conta da rede apontam para as rotas da rede", async () => {
    semearSalvosMock([{ relatorio: RELATORIO_EDA_FIXTURE }]);
    render(RedeRelatoriosSalvosPage);
    const link = await screen.findByRole("link", { name: /Abrir/ });
    expect(link.getAttribute("href")).toMatch(/^\/rede\/relatorios\/salvos\/\d+$/);
    expect(screen.getByRole("link", { name: "Novo relatório" })).toHaveAttribute("href", "/rede/relatorios");
  });
});
