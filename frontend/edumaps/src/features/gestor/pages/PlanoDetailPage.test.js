// src/features/gestor/pages/PlanoDetailPage.test.js — acompanhamento e edição (#371).
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import PlanoDetailPage from "./PlanoDetailPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "../utils/gestorSession.js";
import { addToast } from "@/shared/stores/toastStore.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";
import { resetPlanosMock } from "../mocks/planosHandlers.js";
import { server } from "../../../mocks/server.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));

const abrir = (id) => {
  window.history.pushState({}, "", `/gestor/planos/${id}`);
  return render(PlanoDetailPage);
};

describe("PlanoDetailPage", () => {
  beforeEach(() => {
    window.localStorage.clear();
    resetPlanosMock();
    setSessaoToken(SESSION_TOKEN);
    setApiToken(SESSION_TOKEN);
    vi.spyOn(window, "confirm").mockReturnValue(true);
    vi.clearAllMocks();
  });
  afterEach(() => {
    setApiToken(null);
    vi.restoreAllMocks();
  });

  it("mostra o andamento com N de M e a meta oficial com fonte", async () => {
    abrir(1);
    expect(await screen.findByRole("heading", { name: "Plano de ação 2026" })).toBeInTheDocument();
    // meta do IDEB: base 5,0 → alvo 6,0, atual 5,4 (2023) = 40%; meta manual sem medição
    expect(screen.getByLabelText("Progresso da meta Subir o IDEB dos anos iniciais: 40%")).toBeInTheDocument();
    expect(screen.getAllByText("1 de 2 meta(s) medida(s)").length).toBeGreaterThan(0);
    expect(screen.getByText(/INEP — IDEB · base 5 → alvo 6/)).toBeInTheDocument();
    expect(screen.getByText("Sem medição")).toBeInTheDocument();
    expect(screen.queryByText("0%")).not.toBeInTheDocument();
  });

  it("leva ao relatório de acompanhamento (#374)", async () => {
    abrir(1);
    await screen.findByRole("heading", { name: "Plano de ação 2026" });
    expect(screen.getByRole("link", { name: "🖨️ Relatório" })).toHaveAttribute("href", "/gestor/planos/1/relatorio");
  });

  it("textos com os espaços certos (separadores e unidade)", async () => {
    abrir(1);
    await screen.findByRole("heading", { name: "Plano de ação 2026" });
    const txt = document.body.textContent.replace(/\s+/g, " ");
    expect(txt).toContain("alvo 6 pontos (0 a 10) · atual 5,4 (2023)");
    expect(txt).toContain("prazo 05/03/2026 · Coordenação · R$ 1.500 (PDDE) · executado R$ 900 em 08/03/2026 · meta: Subir o IDEB dos anos iniciais");
    expect(txt).toContain("Reforço de leitura · prazo 05/03/2026 · Coordenação");
    expect(txt).toContain("Conselho escolar de fevereiro · 20/02/2026");
    expect(txt).not.toMatch(/\S·|\d[a-z]/);
    // "%" cola no número (P1-PG-06)
    expect(txt).toContain("Meta manual · base 20% → alvo 12%");
    expect(txt).not.toMatch(/\d %/);
  });

  it("destaca a ação atrasada", async () => {
    abrir(1);
    await screen.findByRole("heading", { name: "Plano de ação 2026" });
    expect(screen.getByRole("heading", { name: "Atrasadas" })).toBeInTheDocument();
    expect(screen.getAllByText("atrasada").length).toBe(1);
  });

  it("registra uma medição manual e o progresso aparece", async () => {
    abrir(1);
    await screen.findByText("Reduzir faltas");
    await fireEvent.click(screen.getByRole("button", { name: "+ Registrar medição" }));
    await fireEvent.input(screen.getByLabelText("Valor"), { target: { value: "16" } });
    await fireEvent.click(screen.getByRole("button", { name: "Registrar" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Medição registrada.", "success"));
    // reduzir 20 → 12, atual 16 = 50%
    expect(await screen.findByLabelText("Progresso da meta Reduzir faltas: 50%")).toBeInTheDocument();
    expect(screen.getAllByText("2 de 2 meta(s) medida(s)").length).toBeGreaterThan(0);
  });

  it("adiciona meta ligada a indicador oficial com o último valor da escola", async () => {
    abrir(1);
    await screen.findByText("Melhorar a aprendizagem");
    await fireEvent.click(screen.getByRole("button", { name: "+ Meta" }));
    await fireEvent.change(screen.getByLabelText("Indicador oficial (opcional)"), { target: { value: "matriculas_total" } });
    expect(screen.getByText(/Último valor da escola: 320 \(2025\)/)).toBeInTheDocument();
    await fireEvent.input(screen.getByLabelText("Alvo"), { target: { value: "350" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar meta" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Meta adicionada.", "success"));
    expect(await screen.findByText("Matrículas — total da educação básica")).toBeInTheDocument();
  });

  it("indicador sem dado da escola avisa que a meta fica sem dado", async () => {
    abrir(1);
    await screen.findByText("Melhorar a aprendizagem");
    await fireEvent.click(screen.getByRole("button", { name: "+ Meta" }));
    await fireEvent.change(screen.getByLabelText("Indicador oficial (opcional)"), { target: { value: "infra_quadra" } });
    expect(screen.getByText(/A fonte não tem valor desta escola/)).toBeInTheDocument();
  });

  it("avisa que a secretaria da rede vê o plano e pede cargo no responsável (#407)", async () => {
    abrir(1);
    await screen.findByText("Melhorar a aprendizagem");
    expect(screen.getByLabelText("Quem vê o plano")).toHaveTextContent(/secretaria de educação da sua rede.*só para leitura/);
    await fireEvent.click(screen.getByRole("button", { name: "+ Ação" }));
    const responsavel = screen.getByPlaceholderText("Ex.: Coordenação pedagógica");
    expect(responsavel).toHaveAccessibleDescription(/Prefira o cargo ou a equipe ao nome/);
  });

  it("adiciona uma ação e conclui", async () => {
    abrir(1);
    await screen.findByText("Melhorar a aprendizagem");
    await fireEvent.click(screen.getByRole("button", { name: "+ Ação" }));
    await fireEvent.input(screen.getByPlaceholderText("Ex.: Reforço de leitura no contraturno"), { target: { value: "Formação de professores" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar ação" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Ação adicionada.", "success"));
    const select = await screen.findByLabelText("Situação de Formação de professores");
    await fireEvent.change(select, { target: { value: "concluida" } });
    await waitFor(() => expect(screen.getByText(/1 de 3 ação\(ões\) concluída\(s\)/)).toBeInTheDocument());
  });

  it("ação paga até o prazo não fica atrasada e oferece concluir (#760)", async () => {
    abrir(1);
    await screen.findByText("Melhorar a aprendizagem");
    await fireEvent.click(screen.getByRole("button", { name: "+ Ação" }));
    await fireEvent.input(screen.getByPlaceholderText("Ex.: Reforço de leitura no contraturno"), { target: { value: "Compra de livros" } });
    await fireEvent.input(screen.getByLabelText("Prazo"), { target: { value: "2026-03-05" } });
    await fireEvent.input(screen.getByLabelText("Executado em"), { target: { value: "2026-03-04" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar ação" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Ação adicionada.", "success"));
    // execução registrada: passa a "em andamento" e não entra nos atrasos
    expect(await screen.findByLabelText("Situação de Compra de livros")).toHaveValue("em_andamento");
    expect(screen.getAllByText("atrasada").length).toBe(1);
    const dicas = screen.getAllByTestId("executada-concluir");
    const dica = dicas.find((d) => d.textContent.includes("04/03/2026"));
    expect(dica.textContent).toContain("Executada em 04/03/2026. Concluir a ação?");
    await fireEvent.click(screen.getByRole("button", { name: "Concluir ação Compra de livros" }));
    await waitFor(() => expect(screen.getByLabelText("Situação de Compra de livros")).toHaveValue("concluida"));
    expect(screen.queryByRole("button", { name: "Concluir ação Compra de livros" })).not.toBeInTheDocument();
  });

  it("plano encerrado é só leitura e pode ser reaberto", async () => {
    abrir(2);
    expect(await screen.findByRole("heading", { name: "PPP 2025" })).toBeInTheDocument();
    expect(screen.getByText("Plano encerrado: só leitura.")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "+ Objetivo" })).not.toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Reabrir plano" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Plano reaberto.", "success"));
    expect(await screen.findByRole("button", { name: "+ Objetivo" })).toBeInTheDocument();
  });

  it("desliga os alertas de prazo", async () => {
    abrir(1);
    await screen.findByRole("heading", { name: "Plano de ação 2026" });
    await fireEvent.click(screen.getByLabelText("Receber alertas de prazo por e-mail"));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Alertas de prazo desligados.", "success"));
  });

  // Duplo clique em "Salvar" não cria réplica: o botão trava até a resposta.
  describe("duplo envio", () => {
    let posts;
    let chaves;
    const contar = ({ request }) => {
      if (request.method === "POST") chaves.push(request.headers.get("Idempotency-Key"));
      if (request.method === "POST") posts.push(new URL(request.url).pathname);
    };
    beforeEach(() => {
      posts = [];
      chaves = [];
      server.events.on("request:start", contar);
    });
    afterEach(() => server.events.removeListener("request:start", contar));

    it("dois cliques em Salvar meta criam uma meta só", async () => {
      abrir(1);
      await screen.findByText("Melhorar a aprendizagem");
      await fireEvent.click(screen.getByRole("button", { name: "+ Meta" }));
      await fireEvent.input(screen.getByLabelText("Alvo"), { target: { value: "10" } });
      await fireEvent.input(screen.getByPlaceholderText("Ex.: Reduzir as faltas para 12%"), { target: { value: "Meta repetida" } });
      const botao = screen.getByRole("button", { name: "Salvar meta" });
      fireEvent.click(botao);
      fireEvent.click(botao);
      expect(await screen.findByRole("button", { name: "Salvando…" })).toBeDisabled();
      await waitFor(() => expect(addToast).toHaveBeenCalledWith("Meta adicionada.", "success"));
      expect(posts.filter((p) => p.endsWith("/metas"))).toHaveLength(1);
      expect(addToast.mock.calls.filter(([m]) => m === "Meta adicionada.")).toHaveLength(1);
      // #416: o POST leva a chave de idempotência
      expect(chaves[0]).toMatch(/^[0-9a-f-]{36}$/);
    });

    it("dois cliques em Salvar ação criam uma ação só", async () => {
      abrir(1);
      await screen.findByText("Melhorar a aprendizagem");
      await fireEvent.click(screen.getByRole("button", { name: "+ Ação" }));
      await fireEvent.input(screen.getByPlaceholderText("Ex.: Reforço de leitura no contraturno"), { target: { value: "Ação repetida" } });
      const botao = screen.getByRole("button", { name: "Salvar ação" });
      fireEvent.click(botao);
      fireEvent.click(botao);
      await waitFor(() => expect(addToast).toHaveBeenCalledWith("Ação adicionada.", "success"));
      expect(posts.filter((p) => p.endsWith("/acoes"))).toHaveLength(1);
      expect(screen.getAllByText("Ação repetida")).toHaveLength(1);
    });
  });

  it("#759: vindo do dinheiro (?nova_acao=pdde), o formulário abre com a fonte PDDE e os campos do pagamento", async () => {
    window.history.pushState({}, "", "/gestor/planos/1?nova_acao=pdde");
    render(PlanoDetailPage);
    const form = await screen.findByTestId("form-acao");
    expect(within(form).getByLabelText("Fonte do recurso")).toHaveValue("pdde");
    expect(within(form).getByText(/Pagamento \(para a prestação de contas do PDDE/)).toBeInTheDocument();
    expect(within(form).getByLabelText("CNPJ do fornecedor")).toBeInTheDocument();
    expect(window.location.search).not.toContain("nova_acao");
  });

  it("#840: o painel das normas na ação do PDDE; a decisão vai junto ao salvar", async () => {
    window.history.pushState({}, "", "/gestor/planos/1?nova_acao=pdde");
    render(PlanoDetailPage);
    const form = await screen.findByTestId("form-acao");
    const painel = within(form).getByTestId("painel-diretrizes");
    await fireEvent.input(within(form).getByPlaceholderText(/Reforço de leitura/), { target: { value: "Pagar o vigia noturno" } });
    await fireEvent.click(await within(painel).findByRole("button", { name: "Consultar as normas" }));
    expect(await within(painel).findByText("A norma veda", {}, { timeout: 5000 })).toBeInTheDocument();
    await fireEvent.click(within(painel).getByLabelText("Seguir apesar da vedação"));
    await fireEvent.click(within(form).getByRole("button", { name: "Salvar ação" }));
    expect(addToast).toHaveBeenCalledWith("Diga por que a ação segue apesar da vedação.", "warning");
    await fireEvent.input(within(painel).getByLabelText(/Por quê/), { target: { value: "O conselho aprovou" } });
    await fireEvent.click(within(form).getByRole("button", { name: "Salvar ação" }));
    const linha = await screen.findByText("Normas: A norma veda · segue apesar da vedação");
    expect(linha).toBeInTheDocument();
  }, 10000);

  it("#842: sem decisão, a consulta fica ligada à ação (a rede vê a vedação não decidida)", async () => {
    window.history.pushState({}, "", "/gestor/planos/1?nova_acao=pdde");
    render(PlanoDetailPage);
    const form = await screen.findByTestId("form-acao");
    const painel = within(form).getByTestId("painel-diretrizes");
    await fireEvent.input(within(form).getByPlaceholderText(/Reforço de leitura/), { target: { value: "Pagar o vigia noturno" } });
    await fireEvent.click(await within(painel).findByRole("button", { name: "Consultar as normas" }));
    expect(await within(painel).findByText("A norma veda", {}, { timeout: 5000 })).toBeInTheDocument();
    await fireEvent.click(within(form).getByRole("button", { name: "Salvar ação" }));
    expect(await screen.findByText("Normas: A norma veda · sem decisão")).toBeInTheDocument();
  }, 10000);
});
