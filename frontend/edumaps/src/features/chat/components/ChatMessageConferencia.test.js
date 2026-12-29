// #1095 (rodada AC): as consultas todas, o aviso dos números sem fonte e a
// resposta sem redação com a tabela do resultado.
import { describe, it, expect, vi } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import ChatMessage from "./ChatMessage.svelte";
import { extractConferencia } from "../api/chatApi.js";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default;
  return { BarChartGrouped: stub, LineChart: stub, RadarChart: stub, DonutChart: stub };
});

describe("a resposta confiável do Assistente (#1095)", () => {
  it("extractConferencia: as consultas, a redação e os números; padrões para respostas antigas", () => {
    expect(extractConferencia({})).toEqual({ consultas: [], redacao: "modelo", numeros_sem_fonte: [] });
    const r = extractConferencia({ consultas: [{ sql: "SELECT 1", linhas: 1, origem: [] }], redacao: "resumo", numeros_sem_fonte: ["5,34"] });
    expect(r.consultas).toHaveLength(1);
    expect(r.redacao).toBe("resumo");
    expect(r.numeros_sem_fonte).toEqual(["5,34"]);
  });

  it("os números que não estão nos resultados viram o aviso", () => {
    render(ChatMessage, { role: "assistant", content: "O IDEB é **5,34**; a rede, **5,3**.",
      meta: { numeros_sem_fonte: ["5,34", "5,3"], redacao: "modelo" } });
    const aviso = screen.getByTestId("chat-numeros-sem-fonte");
    expect(aviso).toHaveTextContent("Estes números não aparecem nos resultados das consultas: 5,34; 5,3");
    expect(aviso).toHaveTextContent("Confira no painel");
  });

  it("sem número solto, sem aviso; um só, no singular", () => {
    const { unmount } = render(ChatMessage, { role: "assistant", content: "São 226.", meta: { numeros_sem_fonte: [] } });
    expect(screen.queryByTestId("chat-numeros-sem-fonte")).toBeNull();
    unmount();
    render(ChatMessage, { role: "assistant", content: "São 300.", meta: { numeros_sem_fonte: ["300"] } });
    expect(screen.getByTestId("chat-numeros-sem-fonte")).toHaveTextContent("Este número não aparece");
  });

  it("com mais de uma consulta, a conferência lista todas", () => {
    render(ChatMessage, { role: "assistant", content: "x", meta: {
      sql: "SELECT 2",
      consultas: [{ sql: "SELECT 1 FROM clean.ideb_redes", linhas: 3, origem: [] }, { sql: "SELECT 2", linhas: 1, origem: [] }],
    } });
    const bloco = screen.getByTestId("chat-consultas");
    expect(bloco).toHaveTextContent("Ver as 2 consultas executadas");
    expect(within(bloco).getAllByRole("listitem")).toHaveLength(2);
    expect(bloco).toHaveTextContent("SELECT 1 FROM clean.ideb_redes");
    expect(screen.queryByText("Ver SQL executado")).toBeNull();
  });

  it("uma consulta só: o 'Ver SQL executado' de sempre", () => {
    render(ChatMessage, { role: "assistant", content: "x", meta: { sql: "SELECT 1", consultas: [{ sql: "SELECT 1", linhas: 1 }] } });
    expect(screen.getByText("Ver SQL executado")).toBeInTheDocument();
    expect(screen.queryByTestId("chat-consultas")).toBeNull();
  });

  it("o modelo não redigiu: o aviso e a tabela do resultado no lugar do balão vazio", () => {
    render(ChatMessage, { role: "assistant", content: "", meta: {
      redacao: "vazia", linhas: 3,
      resultado: [{ nu_ano_censo: 2025, qt_mat_bas: 226 }, { nu_ano_censo: 2024, qt_mat_bas: 232 }, { nu_ano_censo: 2023, qt_mat_bas: 242 }],
    } });
    expect(screen.getByTestId("chat-sem-redacao")).toHaveTextContent("O modelo não redigiu a resposta");
    const tabela = screen.getByTestId("chat-tabela-resultado");
    expect(within(tabela).getAllByRole("row")).toHaveLength(4);
    expect(tabela).toHaveTextContent("226");
    expect(screen.queryByTestId("chat-resposta")).toBeNull();
  });

  it("o texto resumido do resultado diz que é um resumo", () => {
    render(ChatMessage, { role: "assistant", content: "Caiu: 242, 232 e 226.", meta: { redacao: "resumo" } });
    expect(screen.getByTestId("chat-resposta")).toHaveTextContent("226");
    expect(screen.getByTestId("chat-redacao-resumo")).toHaveTextContent("resume o resultado");
  });
});
