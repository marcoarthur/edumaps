// #1030: a conferência do Censo da rede.
import { describe, it, expect } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedeConferenciaCenso from "./RedeConferenciaCenso.svelte";

const BASE = { atual: 2025, anterior: 2024, total_escolas: 3, escolas_com_dados: 3,
  proximo_censo: { ano: 2027, data_referencia: "2027-05-26" }, regra: { queda_pct: 20, queda_minima: 10 } };

describe("RedeConferenciaCenso (#1030)", () => {
  it("as escolas com mudança forte, com o motivo", async () => {
    server.use(http.get("/api/rede/censo", () => HttpResponse.json({ ...BASE,
      escolas: [{ cod_inep: 60103001, nome: "Escola A", avisos: ["A matrícula total caiu de 200 para 150 (−25%), de 2024 para 2025.", "Água potável: tinha em 2024 e não tem em 2025."] }] })));
    render(RedeConferenciaCenso);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("1 de 3 escolas da rede teve mudança forte de 2024 para 2025.");
    const e = screen.getByTestId("cc-rede-escola");
    expect(e).toHaveTextContent("Escola A");
    expect(within(e).getAllByRole("listitem")).toHaveLength(2);
    expect(screen.getByTestId("cc-rede-nota")).toHaveTextContent("não recebe correção");
  });

  it("nenhuma escola com mudança forte", async () => {
    server.use(http.get("/api/rede/censo", () => HttpResponse.json({ ...BASE, escolas: [] })));
    render(RedeConferenciaCenso);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Nenhuma escola da rede teve mudança forte de 2024 para 2025.");
    expect(screen.queryByTestId("cc-rede-lista")).toBeNull();
  });
});
