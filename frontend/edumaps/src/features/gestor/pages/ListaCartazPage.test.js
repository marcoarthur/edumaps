// src/features/gestor/pages/ListaCartazPage.test.js — #1175 (rodada LQ)
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "../utils/gestorSession.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";
import { resetCanaisMockState } from "../mocks/canaisHandlers.js";
import ListaCartazPage from "./ListaCartazPage.svelte";

const LISTA = "/api/gestor/:cod_inep/canais/listas/:id";

function abrir(query) {
  window.history.replaceState({}, "", `/gestor/listas/cartaz${query}`);
  return render(ListaCartazPage);
}

function lista(qrcode, extra = {}) {
  return {
    id: 9, cod_inep: 11000040, nome: "Reunião de pais do 6º ano", descricao: "Avisos da reunião de março",
    coleta: "telefone", exige_confirmacao: false, n_membros: 12, qrcode, ...extra,
  };
}

const ATIVO = {
  token: "abcdabcd-1234-4abc-8def-abcdefabcdef",
  url: "http://localhost:5173/inscricao/abcdabcd-1234-4abc-8def-abcdefabcdef",
  expira_em: "2099-03-15T23:59:00Z", usos: 3, max_usos: 50, status: "ativo",
};

describe("ListaCartazPage", () => {
  let publicoAberto;
  beforeEach(() => {
    resetCanaisMockState();
    window.localStorage.clear();
    setSessaoToken(SESSION_TOKEN);
    setApiToken(SESSION_TOKEN);
    publicoAberto = false;
    server.use(
      http.get("/api/school/:inep/info", () => HttpResponse.json({ escola: "Escola Municipal Ipê Amarelo" })),
      http.get("/api/canais/inscricao/:token", () => { publicoAberto = true; return HttpResponse.json({}); }),
    );
  });
  afterEach(() => {
    window.history.replaceState({}, "", "/");
    setApiToken(null);
    vi.restoreAllMocks();
  });

  it("monta o cartaz só com o que é público, e não abre o link (o funil)", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json(lista(ATIVO))));
    abrir("?lista=9");
    const cartaz = await screen.findByTestId("cartaz");
    expect(cartaz).toHaveTextContent("Escola Municipal Ipê Amarelo");
    expect(cartaz).toHaveTextContent("Reunião de pais do 6º ano");
    expect(cartaz).toHaveTextContent("Avisos da reunião de março");
    expect(cartaz.querySelector("svg")).not.toBeNull();
    expect(screen.getByTestId("cartaz-url")).toHaveTextContent(ATIVO.url);
    expect(screen.getByTestId("cartaz-validade")).toHaveTextContent("Inscrições até 15/03/2099.");
    expect(screen.getByTestId("cartaz-privacidade")).toHaveTextContent("Seus dados ficam só com a escola");
    // D-LQ-2: nada de inscritos
    expect(cartaz).not.toHaveTextContent(/12 (contatos|inscri)/);
    expect(screen.getByRole("button", { name: "Imprimir cartaz" })).toBeInTheDocument();
    expect(publicoAberto).toBe(false);
  });

  it("com o QR revogado, não imprime e manda gerar outro (D-LQ-3)", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json(lista({ ...ATIVO, status: "revogado" }))));
    abrir("?lista=9");
    expect(await screen.findByTestId("cartaz-sem-qr")).toHaveTextContent("O QR desta lista está revogado.");
    expect(screen.queryByTestId("cartaz")).toBeNull();
    expect(screen.queryByRole("button", { name: "Imprimir cartaz" })).toBeNull();
  });

  it("sem QR, diz que a lista ainda não tem QR", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json(lista(null))));
    abrir("?lista=9");
    expect(await screen.findByTestId("cartaz-sem-qr")).toHaveTextContent("Esta lista ainda não tem QR.");
  });

  it("lista de outra escola: não encontrada", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json({ error: "Lista não encontrada" }, { status: 404 })));
    abrir("?lista=9");
    await screen.findByText("Lista não encontrada nesta escola.");
  });

  it("sem o nome da escola, o cartaz segue sem a linha", async () => {
    server.use(
      http.get(LISTA, () => HttpResponse.json(lista(ATIVO))),
      http.get("/api/school/:inep/info", () => HttpResponse.json({ error: "x" }, { status: 404 })),
    );
    abrir("?lista=9");
    const cartaz = await screen.findByTestId("cartaz");
    expect(cartaz).not.toHaveTextContent("Ipê");
  });

  it("LQ-04: com as inscrições desligadas no Painel, não imprime", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json(lista(ATIVO, { inscricao_habilitada: false }))));
    abrir("?lista=9");
    expect(await screen.findByTestId("cartaz-sem-qr")).toHaveTextContent("As inscrições por QR estão desligadas");
    expect(screen.queryByRole("button", { name: "Imprimir cartaz" })).toBeNull();
  });

  it("o link só com o caminho ganha o endereço do site (a câmera não abre caminho)", async () => {
    server.use(http.get(LISTA, () => HttpResponse.json(lista({ ...ATIVO, url: "/inscricao/abc" }))));
    abrir("?lista=9");
    await screen.findByTestId("cartaz");
    expect(screen.getByTestId("cartaz-url")).toHaveTextContent(`${window.location.origin}/inscricao/abc`);
  });
});
