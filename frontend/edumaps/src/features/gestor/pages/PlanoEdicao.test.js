// src/features/gestor/pages/PlanoEdicao.test.js — editar objetivos, metas e ações (#383).
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import PlanoDetailPage from "./PlanoDetailPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "../utils/gestorSession.js";
import { addToast } from "@/shared/stores/toastStore.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";
import { resetPlanosMock } from "../mocks/planosHandlers.js";
import PlanoRelatorioPage from "./PlanoRelatorioPage.svelte";
import { metas as metaApi } from "../api/gestorPlanosApi.js";
import { INEP_PLANOS } from "../mocks/planosFixtures.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));

const abrir = async () => {
  window.history.pushState({}, "", "/gestor/planos/1");
  render(PlanoDetailPage);
  await screen.findByRole("heading", { name: "Plano de ação 2026" });
};
const texto = () => document.body.textContent.replace(/\s+/g, " ");

describe("Edição do plano", () => {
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

  it("edita a ação e mantém as evidências", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar ação Reforço de leitura" }));
    const descricao = screen.getByDisplayValue("Reforço de leitura");
    expect(screen.getByDisplayValue("Coordenação")).toBeInTheDocument();
    expect(screen.getByDisplayValue("2026-03-05")).toBeInTheDocument();
    await fireEvent.input(descricao, { target: { value: "Reforço de leitura no contraturno" } });
    await fireEvent.input(screen.getByDisplayValue("Coordenação"), { target: { value: "Equipe pedagógica" } });
    await fireEvent.input(screen.getByDisplayValue("2026-03-05"), { target: { value: "2026-04-30" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Ação atualizada.", "success"));
    await waitFor(() => expect(texto()).toContain("prazo 30/04/2026 · Equipe pedagógica"));
    // as evidências continuam ligadas à ação
    expect(within(screen.getByLabelText("Evidências de Reforço de leitura no contraturno"))
      .getByRole("link", { name: "Conselho escolar de fevereiro" })).toBeInTheDocument();
  });

  it("não salva a ação com prazo antes do início", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar ação Reforço de leitura" }));
    await fireEvent.input(screen.getByDisplayValue("2026-03-05"), { target: { value: "2026-01-01" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    expect(addToast).toHaveBeenCalledWith("O prazo da ação não pode ser antes do início.", "warning");
    expect(screen.getByRole("button", { name: "Salvar alterações" })).toBeInTheDocument();
  });

  it("#717: com a fonte PDDE, os dados do pagamento aparecem e o CPF é recusado", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar ação Reforço de leitura" }));
    await fireEvent.change(screen.getByLabelText("Fonte do recurso"), { target: { value: "fundeb" } });
    expect(screen.queryByPlaceholderText("Só CNPJ (não CPF)")).not.toBeInTheDocument();
    await fireEvent.change(screen.getByLabelText("Fonte do recurso"), { target: { value: "pdde" } });
    const cnpj = await screen.findByPlaceholderText("Só CNPJ (não CPF)");
    await fireEvent.input(cnpj, { target: { value: "123.456.789-09" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    expect(addToast).toHaveBeenCalledWith("CPF não é aceito: informe o CNPJ do fornecedor (pessoa jurídica).", "warning");
    expect(screen.getByRole("button", { name: "Salvar alterações" })).toBeInTheDocument();
  });

  it("edita a meta manual e o andamento acompanha", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar meta Reduzir faltas" }));
    expect(screen.getByText(/Meta manual\. O tipo da meta não muda na edição/)).toBeInTheDocument();
    expect(screen.getByText(/de onde o andamento é medido até o alvo/)).toBeInTheDocument();
    await fireEvent.input(screen.getByDisplayValue("12"), { target: { value: "10" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Meta atualizada.", "success"));
    await waitFor(() => expect(texto()).toContain("base 20% → alvo 10%"));
  });

  it("meta oficial: o indicador não muda na edição", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar meta Subir o IDEB dos anos iniciais" }));
    expect(screen.getByText(/Indicador oficial: IDEB — anos iniciais\./)).toBeInTheDocument();
    expect(screen.queryByLabelText("Indicador oficial (opcional)")).not.toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Cancelar" }));
    expect(screen.getByRole("button", { name: "Editar meta Subir o IDEB dos anos iniciais" })).toBeInTheDocument();
  });

  it("edita o título do objetivo", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Editar objetivo Melhorar a aprendizagem" }));
    await fireEvent.input(screen.getByDisplayValue("Melhorar a aprendizagem"),
      { target: { value: "Melhorar a aprendizagem em leitura" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Objetivo atualizado.", "success"));
    expect(await screen.findByRole("heading", { name: "Melhorar a aprendizagem em leitura" })).toBeInTheDocument();
  });

  it("plano encerrado não mostra os botões de editar", async () => {
    await abrir();
    await fireEvent.click(screen.getByRole("button", { name: "Encerrar plano" }));
    await screen.findByRole("button", { name: "Reabrir plano" });
    expect(screen.queryByRole("button", { name: /^Editar / })).not.toBeInTheDocument();
  });

  it("gráfico da meta com legenda e os anos", async () => {
    await abrir();
    const fig = screen.getByRole("img", { name: "Histórico de Subir o IDEB dos anos iniciais" }).closest("figure");
    const t = fig.textContent.replace(/\s+/g, " ");
    expect(t).toContain("2021");
    expect(t).toContain("2023");
    expect(t).toContain("linha de base (5)");
    expect(t).toContain("alvo (6)");
    // legível sem aproximar (P1-PG-07): a legenda não usa letra menor que 12 px
    expect(fig.querySelector("figcaption").className).toContain("text-xs");
  });
  it("base da meta oficial ajustada pela escola fica marcada (P2-PG-05)", async () => {
    await abrir();
    expect(texto()).not.toContain("ajustada pela escola");
    await fireEvent.click(screen.getByRole("button", { name: "Editar meta Subir o IDEB dos anos iniciais" }));
    expect(screen.getByText(/Valor oficial da fonte quando a meta foi criada:/).textContent.replace(/\s+/g, " "))
      .toContain("Valor oficial da fonte quando a meta foi criada: 5.");
    await fireEvent.input(screen.getByDisplayValue("5"), { target: { value: "4.5" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Meta atualizada.", "success"));
    await waitFor(() => expect(texto()).toContain("base 4,5 (ajustada pela escola; oficial: 5) → alvo 6"));
  });

  it("o relatório marca a base ajustada e explica no rodapé", async () => {
    await metaApi.update(INEP_PLANOS, 1, 100, { linha_base: 4.5 });
    window.history.pushState({}, "", "/gestor/planos/1/relatorio");
    render(PlanoRelatorioPage);
    const celula = (await screen.findByText(/ajustada pela escola; oficial: 5/)).closest("td");
    expect(celula.textContent).toMatch(/^4,5\s*ajustada pela escola; oficial: 5$/);
    expect(screen.getByText(/a escola mudou a linha de base de uma meta oficial/)).toBeInTheDocument();
  });
  it("registra o custo executado na ação (#395)", async () => {
    await abrir();
    expect(texto()).toContain("R$ 1.500 (PDDE) · executado R$ 900 em 08/03/2026");
    await fireEvent.click(screen.getByRole("button", { name: "Editar ação Busca ativa" }));
    await fireEvent.input(screen.getByLabelText("Custo executado (R$)"), { target: { value: "250" } });
    await fireEvent.input(screen.getByLabelText("Executado em"), { target: { value: "2026-03-09" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar alterações" }));
    await waitFor(() => expect(addToast).toHaveBeenCalledWith("Ação atualizada.", "success"));
    await waitFor(() => expect(texto()).toContain("executado R$ 250 em 09/03/2026"));
  });
  it("sugere o indicador oficial para meta manual parecida, sem obrigar (#397)", async () => {
    await abrir();
    await fireEvent.click(screen.getAllByRole("button", { name: "+ Meta" })[0]);
    await fireEvent.input(screen.getByPlaceholderText("Ex.: Reduzir as faltas para 12%"), { target: { value: "Aumentar as matrículas" } });
    const aviso = await screen.findByLabelText("Sugestão de indicador oficial");
    expect(aviso).toHaveTextContent("Matrículas — total da educação básica");
    await fireEvent.click(screen.getByRole("button", { name: "Manter meta manual" }));
    expect(screen.queryByLabelText("Sugestão de indicador oficial")).not.toBeInTheDocument();

    await fireEvent.input(screen.getByPlaceholderText("Ex.: Reduzir as faltas para 12%"), { target: { value: "Construir a quadra" } });
    expect(screen.queryByLabelText("Sugestão de indicador oficial")).not.toBeInTheDocument();
  });

  it("usar a sugestão liga a meta ao indicador", async () => {
    await abrir();
    await fireEvent.click(screen.getAllByRole("button", { name: "+ Meta" })[0]);
    await fireEvent.input(screen.getByPlaceholderText("Ex.: Reduzir as faltas para 12%"), { target: { value: "Ter quadra de esportes" } });
    await fireEvent.click(await screen.findByRole("button", { name: "Usar este indicador" }));
    expect(screen.getByLabelText("Indicador oficial (opcional)").value).toBe("infra_quadra");
    expect(screen.queryByLabelText("Sugestão de indicador oficial")).not.toBeInTheDocument();
  });
});
