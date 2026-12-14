// src/features/config/pages/ConfigAjudaPage.test.js — #887: a ajuda do painel, só para admin.
import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import ConfigAjudaPage from "./ConfigAjudaPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN, SESSION_GESTOR } from "@/features/gestor/mocks/fixtures.js";

describe("ConfigAjudaPage (#887)", () => {
  beforeEach(() => {
    window.localStorage.clear();
    setSessaoToken(SESSION_TOKEN);
    setApiToken(SESSION_TOKEN);
  });
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
    window.history.replaceState({}, "", "/");
  });

  it("mostra categorias, grupos e cada item com o que faz, quando, padrão e cuidado", async () => {
    render(ConfigAjudaPage);
    expect(await screen.findByRole("heading", { name: "Integrações" })).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Portal de Dados Abertos (dados.gov.br)" })).toBeInTheDocument();
    expect(screen.getByText("A vigia diária do dados.gov.br.")).toBeInTheDocument();

    const chave = within(screen.getByRole("article", { name: "Chave da API" }));
    expect(chave.getByText("A chave que autoriza consultar o catálogo.")).toBeInTheDocument();
    expect(chave.getByText(/gere com a conta gov\.br/)).toBeInTheDocument();
    expect(chave.getByText("segredo (cifrado)")).toBeInTheDocument();
    expect(chave.queryByText(/Exemplo/)).toBeNull(); // segredo: sem exemplo

    const ligado = within(screen.getByRole("article", { name: "Canal e-mail ativado" }));
    expect(ligado.getByText("Desligado.")).toBeInTheDocument();

    const fuso = within(screen.getByRole("article", { name: "Fuso horário" }));
    expect(fuso.getByText("Em breve")).toBeInTheDocument();

    const nav = within(screen.getByRole("navigation", { name: "Categorias da ajuda" }));
    expect(nav.getByRole("link", { name: "Canais de comunicação" })).toHaveAttribute("href", "#cat-canais");
  });

  it("a busca filtra os itens, sem acento", async () => {
    render(ConfigAjudaPage);
    await screen.findByRole("article", { name: "Chave da API" });
    await fireEvent.input(screen.getByLabelText("Buscar na ajuda"), { target: { value: "catalogo" } });
    expect(screen.getByRole("article", { name: "Chave da API" })).toBeInTheDocument();
    expect(screen.queryByRole("article", { name: "Porta SMTP" })).toBeNull();
    expect(screen.queryByRole("heading", { name: "Canais de comunicação" })).toBeNull();
    expect(screen.getByText("1 item")).toBeInTheDocument();
    await fireEvent.input(screen.getByLabelText("Buscar na ajuda"), { target: { value: "xyzzy" } });
    expect(screen.getByText(/Nenhum item com/)).toBeInTheDocument();
  });

  it("abre no item da âncora (/config/ajuda#<chave>)", async () => {
    window.history.replaceState({}, "", "/config/ajuda#canais.email.smtp_port");
    const scroll = vi.fn();
    window.HTMLElement.prototype.scrollIntoView = scroll;
    render(ConfigAjudaPage);
    const porta = await screen.findByRole("article", { name: "Porta SMTP" });
    await vi.waitFor(() => expect(document.activeElement).toBe(porta));
    expect(scroll).toHaveBeenCalled();
  });

  it("gestor sem perfil de admin: não vê a ajuda", async () => {
    let pediu = false;
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ ...SESSION_GESTOR, access_role: "gestor" })),
      http.get("/api/admin/config/ajuda", () => {
        pediu = true;
        return HttpResponse.json({ categories: [] });
      }),
    );
    render(ConfigAjudaPage);
    expect(await screen.findByText(/restrito a administradores/)).toBeInTheDocument();
    expect(pediu).toBe(false);
    expect(screen.queryByRole("article")).toBeNull();
  });

  it("sem sessão: pede o login", async () => {
    window.localStorage.clear();
    setApiToken(null);
    render(ConfigAjudaPage);
    expect(await screen.findByText("Entre como administrador.")).toBeInTheDocument();
  });
});
