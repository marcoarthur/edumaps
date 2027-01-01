// src/features/gestor/pages/GestorPesquisasPage.test.js
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import GestorPesquisasPage from "./GestorPesquisasPage.svelte";
import { addToast } from "@/shared/stores/toastStore.js";
import { setApiToken } from "@/shared/api/client.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";

vi.mock("@/shared/stores/toastStore.js", () => ({
  addToast: vi.fn(),
}));

function renderWithQuery(query) {
  window.history.replaceState({}, "", `/gestor/pesquisas${query}`);
  return render(GestorPesquisasPage);
}

const logado = () => window.localStorage.setItem("edumaps_gestor_token", SESSION_TOKEN);

describe("GestorPesquisasPage", () => {
  beforeEach(() => {
    window.localStorage.clear();
    setApiToken(null);
    vi.clearAllMocks();
  });
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem sessão, pede login em vez de listar", async () => {
    renderWithQuery("?inep=11000040");

    await screen.findByText(/Entre para ver as pesquisas da sua escola/);
    expect(screen.queryByText("Pesquisa de clima escolar")).not.toBeInTheDocument();
  });

  it("lista as pesquisas da escola da sessão (via MSW)", async () => {
    logado();
    renderWithQuery("");

    await screen.findByText("Pesquisa de clima escolar");
    expect(screen.getByText("Rascunho")).toBeInTheDocument();
    expect(screen.getByText("Publicada")).toBeInTheDocument();
    expect(screen.getByText("Semana de ciências: temas de interesse")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "+ Nova pesquisa" }).getAttribute("href")).toBe(
      "/gestor/pesquisas/nova?inep=11000040",
    );
    expect(screen.getByText(/Logado como/)).toBeInTheDocument();
  });

  it("ignora o INEP da URL: a escola vem da sessão", async () => {
    logado();
    renderWithQuery("?inep=99999999");

    await screen.findByText("Pesquisa de clima escolar");
  });

  it("apaga a identidade antiga por escola guardada no navegador", async () => {
    logado();
    window.localStorage.setItem("edumaps_gestor_11000040", JSON.stringify({ nome: "Marina" }));
    renderWithQuery("");

    await screen.findByText("Pesquisa de clima escolar");
    expect(window.localStorage.getItem("edumaps_gestor_11000040")).toBeNull();
    expect(window.localStorage.getItem("edumaps_gestor_token")).toBe(SESSION_TOKEN);
  });

  it("exibe estado vazio para escola sem pesquisas", async () => {
    logado();
    server.use(http.get("/api/gestor/pesquisas", () => HttpResponse.json([])));
    renderWithQuery("");

    await screen.findByText(/Nenhuma pesquisa ainda/);
    expect(screen.getByRole("link", { name: "Criar a primeira pesquisa" })).toBeInTheDocument();
  });

  it("exclui um rascunho após confirmação", async () => {
    logado();
    vi.spyOn(window, "confirm").mockReturnValue(true);
    renderWithQuery("");
    await screen.findByText("Pesquisa de clima escolar");

    await fireEvent.click(screen.getByRole("button", { name: "Excluir" }));

    await waitFor(() =>
      expect(addToast).toHaveBeenCalledWith("Rascunho excluído.", "success"),
    );
    window.confirm.mockRestore();
  });

  it("cancela a exclusão se o usuário desistir", async () => {
    logado();
    vi.spyOn(window, "confirm").mockReturnValue(false);
    renderWithQuery("");
    await screen.findByText("Pesquisa de clima escolar");

    await fireEvent.click(screen.getByRole("button", { name: "Excluir" }));
    expect(addToast).not.toHaveBeenCalled();
    window.confirm.mockRestore();
  });

  it("#1171: diz quantos responderam e encerra com a confirmação na linha", async () => {
    logado();
    let encerrou = null;
    server.use(
      http.post("/api/gestor/pesquisas/:id/encerrar", ({ params }) => {
        encerrou = params.id;
        return HttpResponse.json({ id: Number(params.id), status: "arquivada" });
      }),
    );
    renderWithQuery("");
    await screen.findByText("Semana de ciências: temas de interesse");
    expect(screen.getByTestId("pesq-n-respostas")).toHaveTextContent("7 respostas");

    await fireEvent.click(screen.getByRole("button", { name: "Encerrar" }));
    expect(screen.getByTestId("pesq-encerrar-confirma")).toHaveTextContent(/não recebe|para de aceitar/);
    expect(encerrou).toBeNull();
    await fireEvent.click(screen.getByRole("button", { name: "Encerrar" }));

    await waitFor(() => expect(addToast).toHaveBeenCalledWith(
      "Pesquisa encerrada. O link não recebe mais respostas.", "success",
    ));
    expect(encerrou).toBe("2");
  });

  it("#1171: a encerrada mostra a data e não oferece o link nem o encerrar", async () => {
    logado();
    server.use(http.get("/api/gestor/pesquisas", () => HttpResponse.json([{
      id: 3, cod_inep: 11000040, gestor_id: 7, titulo: "Festa junina", status: "arquivada",
      token: "cccccccc-bbbb-4ccc-8ddd-eeeeeeeeeeee", gestor: { nome: "Marina Souza" },
      n_perguntas: 2, n_respostas: 1, created_at: "2026-05-01T10:00:00", updated_at: "2026-06-02T10:00:00",
    }])));
    renderWithQuery("");
    await screen.findByText("Festa junina");
    expect(screen.getByText("Encerrada")).toBeInTheDocument();
    expect(screen.getByText(/encerrada em 02\/06\/2026/)).toBeInTheDocument();
    expect(screen.getByTestId("pesq-n-respostas")).toHaveTextContent("1 resposta");
    expect(screen.queryByRole("button", { name: "Copiar link" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Encerrar" })).toBeNull();
    expect(screen.getByRole("link", { name: "Resultados" })).toBeInTheDocument();
  });
});
