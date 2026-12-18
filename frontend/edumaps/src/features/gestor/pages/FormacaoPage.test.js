// #993 (rodada PD): a trilha de formação em gestão, na página da diretora.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import FormacaoPage from "./FormacaoPage.svelte";

describe("FormacaoPage (#993)", () => {
  beforeEach(() => {
    server.use(http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })));
  });

  it("lista as ofertas na ordem do servidor, com a carga declarada, a fonte e o aviso da conferência antiga", async () => {
    render(FormacaoPage);
    expect(await screen.findByTestId("formacao-aviso")).toHaveTextContent("não é ranking nem recomendação");
    const itens = screen.getAllByTestId("formacao-item");
    expect(itens.map((i) => i.querySelector("a").textContent)).toEqual([
      "Formação de diretoras da rede", "Gestão democrática na UF", "Curso nacional de gestão escolar"]);
    expect(itens[0]).toHaveTextContent("da sua rede");
    expect(itens[0]).toHaveTextContent("120 h declaradas (80 h ou mais) · híbrida · gratuita");
    expect(itens[0]).toHaveTextContent("Turma em março");
    expect(itens[1]).toHaveTextContent("da UF (ZZ)");
    expect(itens[1]).toHaveTextContent("40 h declaradas · presencial · paga");
    expect(within(itens[1]).getByTestId("formacao-antiga")).toHaveTextContent("confira se ainda há turmas");
    expect(within(itens[2]).queryByTestId("formacao-antiga")).toBeNull();
    expect(itens[2].querySelector("a")).toHaveAttribute("href", "https://exemplo.test/nacional");
    expect(itens[2].querySelector("a")).toHaveAttribute("rel", "noopener noreferrer");
    expect(document.body).not.toHaveTextContent(/recomendad/i);
  });

  it("sem formação cadastrada, diz de onde elas vêm", async () => {
    server.use(http.get("/api/gestor/:inep/formacoes", () => HttpResponse.json({ aviso: "x", formacoes: [] })));
    render(FormacaoPage);
    expect(await screen.findByTestId("formacao-vazia")).toHaveTextContent("depois de conferidas no site oficial");
  });

  it("a conta não confirmada recebe o recado, não um erro", async () => {
    server.use(http.get("/api/gestor/:inep/formacoes", () => HttpResponse.json({ error: "x", motivo: "conta_nao_confirmada" }, { status: 403 })));
    render(FormacaoPage);
    expect(await screen.findByText(/com a conta confirmada pela rede/)).toBeInTheDocument();
  });
});
