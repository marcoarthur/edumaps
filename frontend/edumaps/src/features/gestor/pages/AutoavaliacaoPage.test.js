// #1033 (rodada OP, OP-07): o painel da autoavaliação da escola.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import AutoavaliacaoPage from "./AutoavaliacaoPage.svelte";
import { CATALOGO } from "@/features/autoavaliacao/mocks/handlers.js";

describe("AutoavaliacaoPage (#1033)", () => {
  beforeEach(() => {
    server.use(http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })));
  });

  it("sem registro: convida a registrar e explica como fazer, com a fonte e a licença", async () => {
    render(AutoavaliacaoPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Ainda não há autoavaliação de 2026.");
    expect(screen.getByTestId("autoavaliacao-registrar")).toHaveTextContent("Registrar a autoavaliação de 2026");
    expect(screen.getByTestId("autoavaliacao-registrar")).toHaveAttribute("href", "/gestor/autoavaliacao/2026/editar");
    expect(screen.queryByTestId("autoavaliacao-painel")).toBeNull();
    expect(screen.getByTestId("autoavaliacao-fonte")).toHaveTextContent("autorização dos organizadores");
    expect(screen.getByTestId("autoavaliacao-passos")).toHaveTextContent("Não é uma média");
  });

  it("o painel mostra as cores com a forma, ano a ano", async () => {
    server.use(http.get("/api/gestor/:inep/autoavaliacao", () => HttpResponse.json({
      ano_atual: 2026, catalogo: CATALOGO, anos: [
        { ano: 2026, situacao: "rascunho", dimensoes_registradas: 1, prioridades: 0, no_plano: 0, cores: { "1.0": "amarelo", "1.1": "verde" } },
        { ano: 2025, situacao: "concluida", dimensoes_registradas: 2, prioridades: 2, no_plano: 2, cores: { "1.0": "vermelho", "1.1": "vermelho", "7.1": "vermelho" } },
      ] })));
    render(AutoavaliacaoPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Autoavaliação de 2026 em registro: 1 de 2 dimensões registradas.");
    expect(screen.getByTestId("autoavaliacao-registrar")).toHaveTextContent("Continuar o registro de 2026");
    const painel = screen.getByTestId("autoavaliacao-painel");
    expect(within(painel).getAllByRole("columnheader").map((h) => h.textContent)).toEqual(["Dimensão e indicador", "2026 (em registro)", "2025"]);
    const dim1 = within(painel).getAllByTestId("painel-dimensao")[0];
    const marcas = within(dim1).getAllByTestId("cor-marca");
    expect(marcas.map((m) => m.dataset.cor)).toEqual(["amarelo", "vermelho"]);
    expect(marcas[0]).toHaveTextContent(/▲\s*Amarelo/);
    expect(screen.getByTestId("autoavaliacao-legenda")).toHaveTextContent(/■\s*Vermelho: inexistente/);
  });
});
