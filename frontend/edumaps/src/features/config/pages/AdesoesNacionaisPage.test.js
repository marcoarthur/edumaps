// src/features/config/pages/AdesoesNacionaisPage.test.js — #869: as janelas nacionais no admin.
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import AdesoesNacionaisPage from "./AdesoesNacionaisPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN, SESSION_GESTOR } from "@/features/gestor/mocks/fixtures.js";

const PROG = [{ id: "diversidades-campo", nome: "PDDE Equidade, Diversidades, Educação do Campo" }];
const REDE = { id: 9, programa: "diversidades-campo", nome: PROG[0].nome, inicio: "2026-12-01", fim: "2026-12-20",
  aviso_url: "https://www.gov.br/rede", observacao: null, escopo: "rede", tp_dependencia: 3, co_municipio: 1100015 };

describe("AdesoesNacionaisPage (#869)", () => {
  beforeEach(() => {
    window.localStorage.clear();
    setSessaoToken(SESSION_TOKEN);
    setApiToken(SESSION_TOKEN);
  });
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
  });

  it("o admin informa e remove a janela nacional, sem rede", async () => {
    let enviado = null;
    let janelas = [];
    server.use(
      http.get("/api/admin/adesoes", () => HttpResponse.json({ programas: PROG, janelas })),
      http.post("/api/admin/adesoes", async ({ request }) => {
        enviado = await request.json();
        janelas = [{ ...enviado, id: 3, nome: PROG[0].nome, escopo: "nacional", tp_dependencia: null, co_municipio: null }];
        return HttpResponse.json({ id: 3, janelas }, { status: 201 });
      }),
      http.delete("/api/admin/adesoes/3", () => { janelas = []; return HttpResponse.json({ janelas }); }),
    );
    render(AdesoesNacionaisPage);
    expect(await screen.findByRole("heading", { name: "Janelas de adesão nacionais" })).toBeInTheDocument();
    const f = await screen.findByRole("form", { name: "Informar janela de adesão" });
    expect(within(f).queryByLabelText("Rede")).toBeNull();
    await within(f).findByRole("option", { name: PROG[0].nome });
    await fireEvent.change(within(f).getByLabelText("Programa"), { target: { value: "diversidades-campo" } });
    await fireEvent.input(within(f).getByLabelText("Início"), { target: { value: "2026-12-10" } });
    await fireEvent.input(within(f).getByLabelText("Fim"), { target: { value: "2026-12-31" } });
    await fireEvent.input(within(f).getByLabelText("Link do aviso oficial"), { target: { value: "https://www.gov.br/mec/campo" } });
    await fireEvent.submit(f);
    expect(await screen.findByRole("status")).toHaveTextContent("As escolas compatíveis de todas as redes recebem o aviso do assessor.");
    expect(enviado).toEqual({ programa: "diversidades-campo", inicio: "2026-12-10", fim: "2026-12-31",
      aviso_url: "https://www.gov.br/mec/campo", observacao: null });
    const lista = screen.getByRole("list", { name: "Janelas de adesão informadas" });
    expect(lista).toHaveTextContent("nacional (administração do EduMaps)");
    await fireEvent.click(within(lista).getByRole("button", { name: /^Remover a janela de/ }));
    expect(await screen.findByText("Janela removida.")).toBeInTheDocument();
  });

  it("a janela de uma rede, se vier, não é removível pelo admin nesta tela", async () => {
    server.use(http.get("/api/admin/adesoes", () => HttpResponse.json({ programas: PROG, janelas: [REDE] })));
    render(AdesoesNacionaisPage);
    const lista = await screen.findByRole("list", { name: "Janelas de adesão informadas" });
    expect(within(lista).queryByRole("button", { name: /Remover/ })).toBeNull();
  });

  it("quem não é admin não vê a tela", async () => {
    server.use(http.get("/api/gestor/me", () => HttpResponse.json({ ...SESSION_GESTOR, access_role: "gestor" })));
    render(AdesoesNacionaisPage);
    expect(await screen.findByText("Acesso restrito a administradores da instalação.")).toBeInTheDocument();
    expect(screen.queryByRole("form")).toBeNull();
  });
});
