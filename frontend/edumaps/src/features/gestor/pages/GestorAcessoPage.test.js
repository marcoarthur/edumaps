// src/features/gestor/pages/GestorAcessoPage.test.js
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import GestorAcessoPage from "./GestorAcessoPage.svelte";
import { setApiToken, getApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "../utils/gestorSession.js";
import { addToast } from "@/shared/stores/toastStore.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));

describe("GestorAcessoPage", () => {
  beforeEach(() => {
    window.localStorage.clear();
    setApiToken(null);
    vi.clearAllMocks();
    server.use(
      http.get("/api/school/:inep/info", ({ params }) =>
        params.inep === "11000040"
          ? HttpResponse.json({ codigo_inep: 11000040, escola: "EMEF Paulo Freire", municipio: "Porto Velho", uf: "RO", tipo: "Municipal" })
          : HttpResponse.json({ error: "Dados não encontrados" }, { status: 404 })),
      http.get("/api/school/suggestions", () => HttpResponse.json([
        { id: 11000040, nome: "EMEF Paulo Freire", municipio: "Porto Velho", uf: "RO", rede: "municipal", situacao: "em_atividade", ano_censo: 2025 },
        { id: 11000041, nome: "EMEF Paulo Freire II", municipio: "Bom Jesus", uf: "PI", rede: "municipal", situacao: "paralisada", ano_censo: 2025 },
      ])),
    );
  });
  afterEach(() => {
    window.history.replaceState({}, "", "/");
    setApiToken(null);
  });

  it("faz login e guarda o token da sessão", async () => {
    window.history.replaceState({}, "", "/gestor");
    render(GestorAcessoPage);

    await screen.findByRole("button", { name: "Criar conta" });
    await fireEvent.input(screen.getByPlaceholderText("voce@escola.gov.br"), {
      target: { value: "marina@edu.gov.br" },
    });
    await fireEvent.input(screen.getByPlaceholderText("Sua senha"), {
      target: { value: "senha123" },
    });
    await fireEvent.click(screen.getByRole("button", { name: "Entrar" }));

    await waitFor(() => expect(getApiToken()).toBe(SESSION_TOKEN));
  });

  it("muitas tentativas (429): mostra a espera e não guarda sessão", async () => {
    server.use(
      http.post("/api/gestor/login", () =>
        HttpResponse.json(
          { error: "Muitas tentativas. Tente de novo em 15 minutos." },
          { status: 429, headers: { "Retry-After": "900" } },
        ),
      ),
    );
    window.history.replaceState({}, "", "/gestor");
    render(GestorAcessoPage);

    await screen.findByRole("button", { name: "Criar conta" });
    await fireEvent.input(screen.getByPlaceholderText("voce@escola.gov.br"), {
      target: { value: "marina@edu.gov.br" },
    });
    await fireEvent.input(screen.getByPlaceholderText("Sua senha"), {
      target: { value: "senha123" },
    });
    await fireEvent.click(screen.getByRole("button", { name: "Entrar" }));

    await screen.findByText("Muitas tentativas. Tente de novo em 15 minutos.");
    expect(getApiToken()).toBeNull();
  });

  it("cadastra o gestor com o INEP pré-preenchido", async () => {
    window.history.replaceState({}, "", "/gestor?inep=11000040&modo=cadastro");
    render(GestorAcessoPage);

    await screen.findByRole("button", { name: "Já tenho conta" });
    // #1177: o INEP da URL já diz de qual escola é, antes de cadastrar
    expect(await screen.findByTestId("cadastro-escola")).toHaveTextContent("EMEF Paulo Freire Porto Velho (RO) · rede municipal");
    expect(screen.getByTestId("cadastro-escola")).toHaveTextContent("INEP 11000040");

    await fireEvent.input(screen.getByPlaceholderText("Seu nome completo"), {
      target: { value: "Marina Souza" },
    });
    await fireEvent.input(screen.getByPlaceholderText("voce@escola.gov.br"), {
      target: { value: "nova.diretora@edu.gov.br" },
    });
    await fireEvent.input(screen.getByPlaceholderText("Mínimo 6 caracteres"), {
      target: { value: "senha123" },
    });
    await fireEvent.click(screen.getByRole("button", { name: /cadastrar e entrar/i }));

    await waitFor(() =>
      expect(addToast).toHaveBeenCalledWith("Cadastro realizado. Bem-vindo(a)!", "success"),
    );
  });

  it("e-mail que já tem conta não é recadastrado: orienta a entrar", async () => {
    window.history.replaceState({}, "", "/gestor?inep=11000040&modo=cadastro");
    render(GestorAcessoPage);

    await screen.findByRole("button", { name: "Já tenho conta" });
    await screen.findByTestId("cadastro-escola");
    await fireEvent.input(screen.getByPlaceholderText("Seu nome completo"), {
      target: { value: "Outra Pessoa" },
    });
    await fireEvent.input(screen.getByPlaceholderText("voce@escola.gov.br"), {
      target: { value: "Marina@Edu.gov.br" },
    });
    await fireEvent.input(screen.getByPlaceholderText("Mínimo 6 caracteres"), {
      target: { value: "outrasenha" },
    });
    await fireEvent.click(screen.getByRole("button", { name: /cadastrar e entrar/i }));

    await screen.findByText(/Este e-mail já tem conta. Entre com sua senha./);
    expect(addToast).not.toHaveBeenCalledWith("Cadastro realizado. Bem-vindo(a)!", "success");
  });

  it("mostra atalho ao painel quando já há sessão", async () => {
    setSessaoToken(SESSION_TOKEN);
    setApiToken(SESSION_TOKEN);
    window.history.replaceState({}, "", "/gestor");
    render(GestorAcessoPage);

    expect(await screen.findByText(/você já está logado/i)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /ir para o painel/i })).toBeInTheDocument();
  });

  it("#1177: procura a escola pelo nome, mostra o município, a UF e a rede, e cadastra", async () => {
    window.history.replaceState({}, "", "/gestor?modo=cadastro");
    let enviado = null;
    server.use(http.post("/api/gestor/pesquisas/perfil", async ({ request }) => {
      enviado = await request.json();
      return HttpResponse.json({ id: 99, cod_inep: 11000040, nome: enviado.nome });
    }));
    render(GestorAcessoPage);
    await screen.findByRole("button", { name: "Já tenho conta" });
    expect(screen.getByTestId("cadastro-confirmacao")).toHaveTextContent("a secretaria da sua rede");
    expect(screen.getByTestId("cadastro-confirmacao")).not.toHaveTextContent("Não verificamos");

    await fireEvent.input(screen.getByRole("combobox"), { target: { value: "Paulo Freire" } });
    const opcao = await screen.findByRole("option", { name: /EMEF Paulo Freire · Porto Velho \(RO\) · rede municipal/ });
    await fireEvent.mouseDown(opcao);
    await fireEvent.click(opcao);
    const cartao = await screen.findByTestId("cadastro-escola");
    expect(cartao).toHaveTextContent("Porto Velho (RO) · rede municipal · INEP 11000040");

    await fireEvent.input(screen.getByPlaceholderText("Seu nome completo"), { target: { value: "Marina Souza" } });
    await fireEvent.input(screen.getByPlaceholderText("voce@escola.gov.br"), { target: { value: "nova@edu.gov.br" } });
    await fireEvent.input(screen.getByPlaceholderText("Mínimo 6 caracteres"), { target: { value: "senha123" } });
    await fireEvent.click(screen.getByRole("button", { name: /cadastrar e entrar/i }));
    await waitFor(() => expect(enviado?.cod_inep).toBe("11000040"));
  });

  it("#1177: a escola paralisada aparece marcada e não pode ser escolhida (D-CG-2)", async () => {
    window.history.replaceState({}, "", "/gestor?modo=cadastro");
    render(GestorAcessoPage);
    await screen.findByRole("button", { name: "Já tenho conta" });
    await fireEvent.input(screen.getByRole("combobox"), { target: { value: "Paulo Freire" } });
    const opcao = await screen.findByRole("option", { name: /EMEF Paulo Freire II/ });
    expect(opcao).toHaveTextContent("paralisada");
    await fireEvent.mouseDown(opcao);
    await fireEvent.click(opcao);
    expect(await screen.findByTestId("cadastro-escola-erro")).toHaveTextContent("não dá para cadastrar a gestão dela");
    expect(screen.queryByTestId("cadastro-escola")).toBeNull();
  });

  it("#1177: sem escolher a escola, não cadastra; INEP inexistente avisa", async () => {
    window.history.replaceState({}, "", "/gestor?modo=cadastro");
    render(GestorAcessoPage);
    await screen.findByRole("button", { name: "Já tenho conta" });
    await fireEvent.click(screen.getByRole("button", { name: /cadastrar e entrar/i }));
    await screen.findByText("Escolha a sua escola (pelo nome ou pelo código INEP).");

    await fireEvent.click(screen.getByRole("button", { name: "Sei o código INEP da escola" }));
    await fireEvent.input(screen.getByPlaceholderText("8 dígitos"), { target: { value: "60999999" } });
    expect(await screen.findByTestId("cadastro-escola-erro")).toHaveTextContent("Não achamos escola com este código INEP");
  });
});
