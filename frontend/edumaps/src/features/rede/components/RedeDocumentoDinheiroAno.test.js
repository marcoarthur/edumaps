import { describe, it, expect, beforeEach, beforeAll, afterAll, vi } from "vitest";
import { render, screen, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { setApiToken } from "@/shared/api/client.js";
import { server } from "../../../mocks/server.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeDocumentoDinheiro from "./RedeDocumentoDinheiro.svelte";

// #1060 (SV-02): o dinheiro do documento segue o ano de referência quando há dado dele.
const pedidos = [];
const espiao = ({ request }) => {
  const u = new URL(request.url);
  if (u.pathname.startsWith("/api/rede/")) pedidos.push(u.pathname + u.search);
};
const VINCULO = { id: 1, tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal" };
const DINHEIRO_2ANOS = {
  vinculos: [VINCULO], escolas: [], nao_ligadas: [],
  totais: [{ ...VINCULO, fonte: "cgu_municipio", nota: "Repasses federais ao município (CGU).", linhas: [
    { ano: 2025, programa: "FUNDEB", valor: 1100, rotulo: "Complementação da União ao Fundeb", acao: "00SB" },
    { ano: 2024, programa: "FUNDEB", valor: 900, rotulo: "Complementação da União ao Fundeb", acao: "00SB" },
  ] }],
};

describe("RedeDocumentoDinheiro: o ano de referência (#1060)", () => {
  beforeAll(() => server.events.on("request:start", espiao));
  afterAll(() => server.events.removeListener("request:start", espiao));
  beforeEach(() => {
    setApiToken(REDE_TOKEN);
    pedidos.length = 0;
  });

  it("com dado do ano: os repasses, a execução e o PDDE de 2024", async () => {
    server.use(http.get("/api/rede/dinheiro", () => HttpResponse.json(DINHEIRO_2ANOS)));
    const onAnos = vi.fn();
    render(RedeDocumentoDinheiro, { props: { ano: 2024, onAnos } });
    expect(await screen.findByRole("table", { name: "Repasses de 2024: rede Municipal de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    expect(await screen.findByRole("heading", { name: "As escolas no FNDE (PDDE) — exercício 2024" })).toBeInTheDocument();
    await waitFor(() => expect(onAnos).toHaveBeenCalled());
    expect(onAnos.mock.calls.at(-1)[0]).toEqual({ repasses: [2024], execucao: ["2024 (fechada)"], pdde: 2024, ano: 2024 });
    expect(pedidos).toContain("/api/rede/dinheiro/execucao?ano_execucao=2024");
    expect(pedidos).toContain("/api/rede/pdde/adimplencia?ano=2024");
  });

  it("sem dado do ano: o último, como antes", async () => {
    const onAnos = vi.fn();
    render(RedeDocumentoDinheiro, { props: { ano: 2023, onAnos } });
    expect(await screen.findByRole("table", { name: "Repasses de 2025: rede Municipal de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    expect(await screen.findByRole("heading", { name: "As escolas no FNDE (PDDE) — exercício 2025" })).toBeInTheDocument();
    await waitFor(() => expect(onAnos).toHaveBeenCalled());
    expect(onAnos.mock.calls.at(-1)[0].pdde).toBe(2025);
    expect(onAnos.mock.calls.at(-1)[0].repasses).toEqual([2025]);
    expect(pedidos).not.toContain("/api/rede/pdde/adimplencia?ano=2023");
  });

  it("sem ano (o modo dos planos): o último de cada bloco, sem pedir ano", async () => {
    render(RedeDocumentoDinheiro);
    expect(await screen.findByRole("table", { name: "Repasses de 2025: rede Municipal de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    await screen.findByRole("heading", { name: "As escolas no FNDE (PDDE) — exercício 2025" });
    expect(pedidos).toContain("/api/rede/dinheiro/execucao");
    expect(pedidos.filter((p) => p.startsWith("/api/rede/pdde/adimplencia"))).toEqual(["/api/rede/pdde/adimplencia"]);
  });
});
