import { describe, it, expect, beforeEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeDocumentoAutoavaliacao from "./RedeDocumentoAutoavaliacao.svelte";

// #1043 (OE-02): a autoavaliação no documento do conselho.
describe("RedeDocumentoAutoavaliacao (#1043)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("no singular", async () => {
    server.use(http.get("/api/rede/autoavaliacao/conselho", () => HttpResponse.json({
      ano: 2026, escolas_rede: 1, escolas_confirmadas: 1, concluidas: 1, em_registro: 1, problemas_encaminhados: 1, escolas_que_encaminharam: 1 })));
    render(RedeDocumentoAutoavaliacao);
    const s = screen.getByTestId("doc-autoavaliacao");
    expect(await screen.findByRole("table")).toBeInTheDocument();
    expect(s).toHaveTextContent(/1 de 1 escola com conta confirmada/);
    expect(s).toHaveTextContent(/1 problema, de 1 escola/);
    expect(s).not.toHaveTextContent("ainda não tem");
  });

  it("sem conta confirmada: uma frase no lugar da tabela", async () => {
    server.use(http.get("/api/rede/autoavaliacao/conselho", () => HttpResponse.json({
      ano: 2026, escolas_rede: 40, escolas_confirmadas: 0, concluidas: 0, em_registro: 0, problemas_encaminhados: 0, escolas_que_encaminharam: 0 })));
    render(RedeDocumentoAutoavaliacao);
    expect(await screen.findByTestId("doc-autoavaliacao-vazio")).toHaveTextContent("Nenhuma das 40 escolas da rede tem conta confirmada");
    expect(screen.queryByRole("table")).not.toBeInTheDocument();
  });

  it("o erro não derruba o documento", async () => {
    server.use(http.get("/api/rede/autoavaliacao/conselho", () => HttpResponse.json({ error: "x" }, { status: 500 })));
    render(RedeDocumentoAutoavaliacao);
    expect(await screen.findByText("Não foi possível ler a autoavaliação das escolas.")).toBeInTheDocument();
  });
});
