// src/features/resposta/pages/PublicaRespostaPage.test.js
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor, cleanup } from "@testing-library/svelte";
import { PUBLIC_TOKEN } from "@/features/gestor/mocks/fixtures.js";
import PublicaRespostaPage from "./PublicaRespostaPage.svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";

function renderPage(token = PUBLIC_TOKEN) {
  return render(PublicaRespostaPage, { props: { token } });
}

async function responderTema(selectText) {
  // pergunta 1 (obrigatória, unica) e pergunta 2 (texto livre)
  await fireEvent.click(screen.getAllByRole("radio")[selectText]);
  await fireEvent.input(screen.getByPlaceholderText("Escreva aqui…"), {
    target: { value: "Feira de foguetes!" },
  });
  await fireEvent.click(screen.getByRole("button", { name: "Enviar resposta" }));
}

describe("PublicaRespostaPage", () => {
  beforeEach(() => {
    window.localStorage.clear();
  });
  afterEach(() => cleanup());

  it("carrega o formulário público pelo token", async () => {
    renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    expect(screen.getByText(/Qual tema você mais quer/)).toBeInTheDocument();
    expect(screen.getAllByRole("radio")).toHaveLength(3);
    expect(screen.getByPlaceholderText("Escreva aqui…")).toBeInTheDocument();
  });

  it("envia a resposta válida e mostra o agradecimento", async () => {
    renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    await responderTema(0);
    await waitFor(() =>
      expect(screen.getByTestId("resposta-enviada")).toBeInTheDocument(),
    );
    expect(screen.getByText(/Obrigado por responder!/)).toBeInTheDocument();
  });

  it("exige as perguntas obrigatórias antes de enviar", async () => {
    renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    await fireEvent.click(screen.getByRole("button", { name: "Enviar resposta" }));

    expect(screen.getByText(/Responda a pergunta obrigatória 1/)).toBeInTheDocument();
    expect(
      screen.queryByTestId("resposta-enviada"),
    ).not.toBeInTheDocument();
  });

  it("bloqueia a segunda resposta do mesmo dispositivo (409)", async () => {
    const first = renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    await responderTema(1);
    await waitFor(() =>
      expect(screen.getByTestId("resposta-enviada")).toBeInTheDocument(),
    );
    first.unmount();

    renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    await responderTema(2);

    await waitFor(() =>
      expect(
        screen.getByText(/Você já respondeu esta pesquisa neste dispositivo/),
      ).toBeInTheDocument(),
    );
  });

  it("mostra erro amigável para link que não abre pesquisa", async () => {
    renderPage("token-inexistente");
    await screen.findByText(/não encontrada ou não publicada/);
    expect(screen.getByText(/Verifique se o link/)).toBeInTheDocument();
  });

  it("#1171: o link da pesquisa encerrada diz quando fechou, sem o formulário", async () => {
    server.use(http.get("/api/gestor/pesquisas/publica/:token", () => HttpResponse.json({
      id: 2, titulo: "Semana de ciências: temas de interesse", descricao: null,
      encerrada: true, encerrada_em: "2026-09-20", perguntas: [],
    })));
    renderPage();
    await screen.findByTestId("pesquisa-encerrada");
    expect(screen.getByTestId("pesquisa-encerrada")).toHaveTextContent(
      "Esta pesquisa foi encerrada em 20/09/2026 e não recebe mais respostas.",
    );
    expect(screen.queryByRole("button", { name: "Enviar resposta" })).toBeNull();
  });

  it("#1171: se encerrar enquanto a pessoa responde, mostra a mensagem do servidor", async () => {
    server.use(http.post("/api/gestor/pesquisas/publica/:token/resposta", () => HttpResponse.json(
      { error: "Esta pesquisa foi encerrada e não recebe mais respostas." }, { status: 409 },
    )));
    renderPage();
    await screen.findByRole("heading", { name: /Semana de ciências/ });
    await responderTema(0);
    await screen.findByText("Esta pesquisa foi encerrada e não recebe mais respostas.");
  });
});
