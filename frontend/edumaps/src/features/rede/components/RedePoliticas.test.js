import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedePoliticas from "./RedePoliticas.svelte";

// #894 (AE-02): a que políticas a rede deveria aderir e quantas escolas isso abre.
describe("RedePoliticas (#894)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("o quadro por política e por programa, com a adesão informada", async () => {
    render(RedePoliticas);
    const t = await screen.findByRole("table", { name: "Políticas da rede Porto Velho — rede Municipal" });
    const pneei = within(t).getByRole("rowheader", { name: /PNEEI/ }).closest("tr");
    expect(pneei).toHaveTextContent("98");
    expect(pneei).toHaveTextContent("Diversidades, Educação Especial (98); Sala de Recursos Multifuncionais (SRM) (70)");
    expect(screen.getByTestId("adesao-pneei")).toHaveTextContent("não informada");
    expect(screen.getByTestId("adesao-pnea_escolar")).toHaveTextContent("aderiu em 10/03/2026");
    const g = screen.getByRole("table", { name: "Programas do PDDE na rede Porto Velho — rede Municipal" });
    const ee = within(g).getByRole("rowheader", { name: "PDDE Equidade, Diversidades, Educação Especial" }).closest("tr");
    expect([...ee.children].slice(1).map((c) => c.textContent.trim())).toEqual(["4", "0", "98", "0", "18"]);
    expect(screen.getByText(/não garante o recurso/)).toBeInTheDocument();
  });

  it("informar a adesão, com a data", async () => {
    let corpo = null;
    server.use(http.put("/api/rede/politicas", async ({ request }) => {
      corpo = await request.json();
      return HttpResponse.json({ politica: corpo.politica, adesao: { aderiu: true, data_adesao: corpo.data_adesao, informado_em: "2026-12-15" } });
    }));
    render(RedePoliticas);
    const sel = await screen.findByLabelText(/^Adesão a Política Nacional de Educação Especial Inclusiva/);
    await fireEvent.change(sel, { target: { value: "sim" } });
    const d = screen.getByLabelText(/^Data da adesão a Política Nacional de Educação Especial Inclusiva/);
    await fireEvent.input(d, { target: { value: "2026-04-01" } });
    const linha = sel.closest("tr");
    await fireEvent.click(within(linha).getByRole("button", { name: "Salvar" }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo).toEqual({ tp_dependencia: 3, co_municipio: 1100205, politica: "pneei", aderiu: true, data_adesao: "2026-04-01" });
    expect(await screen.findByRole("status")).toHaveTextContent("Adesão registrada");
  });

  it("voltar a 'não informada' manda aderiu nulo", async () => {
    let corpo = null;
    server.use(http.put("/api/rede/politicas", async ({ request }) => {
      corpo = await request.json();
      return HttpResponse.json({ politica: corpo.politica, adesao: null });
    }));
    render(RedePoliticas);
    const sel = await screen.findByLabelText("Adesão a Política Nacional de Educação Ambiental Escolar");
    await fireEvent.change(sel, { target: { value: "" } });
    await fireEvent.click(within(sel.closest("tr")).getByRole("button", { name: "Salvar" }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo).toMatchObject({ politica: "pnea_escolar", aderiu: null, data_adesao: null });
  });

  it("o erro do servidor aparece", async () => {
    server.use(http.put("/api/rede/politicas", () => HttpResponse.json({ error: "A data da adesão não pode ser no futuro." }, { status: 400 })));
    render(RedePoliticas);
    const sel = await screen.findByLabelText("Adesão a Novo Pronacampo");
    await fireEvent.change(sel, { target: { value: "nao" } });
    await fireEvent.click(within(sel.closest("tr")).getByRole("button", { name: "Salvar" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("A data da adesão não pode ser no futuro.");
  });
});
