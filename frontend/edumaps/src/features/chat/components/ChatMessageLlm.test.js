// #818 (DW-01): a resposta do Assistente diz quem respondeu (modelo local ou
// remoto) e que os painéis são a referência, com o link do painel da escola.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import ChatMessage from "./ChatMessage.svelte";
import { extractLlm } from "../api/chatApi.js";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default;
  return { BarChartGrouped: stub, LineChart: stub, RadarChart: stub, DonutChart: stub };
});

describe("quem respondeu (#818)", () => {
  it("extractLlm: o Ollama é local; arrays do R viram escalares; mock e vazio, nada", () => {
    expect(extractLlm({ llm: { provider: ["ollama"], model: ["qwen3.5:9b"] } })).toEqual({ provider: "ollama", model: "qwen3.5:9b", local: true });
    expect(extractLlm({ llm: { provider: "gemini", model: "gemini-flash-lite-latest" } })).toEqual({ provider: "gemini", model: "gemini-flash-lite-latest", local: false });
    expect(extractLlm({ llm: { provider: "mock", model: "mock" } })).toBeNull();
    expect(extractLlm({})).toBeNull();
  });

  it("a resposta mostra o modelo e a nota com o link do painel da escola", () => {
    render(ChatMessage, { role: "assistant", content: "São **67** escolas.",
      meta: { llm: { provider: "ollama", model: "qwen3.5:9b", local: true }, cod_inep: 35211576 } });
    expect(screen.getByTestId("chat-llm")).toHaveTextContent("Respondido por qwen3.5:9b (modelo local)");
    const nota = screen.getByTestId("chat-nota-painel");
    expect(nota).toHaveTextContent("pode errar");
    expect(screen.getByRole("link", { name: "da escola" })).toHaveAttribute("href", "/escola/panel?inep=35211576");
  });

  it("remoto; sem llm (mensagens antigas, erro), sem a nota", () => {
    const { unmount } = render(ChatMessage, { role: "assistant", content: "x", meta: { llm: { provider: "gemini", model: "g", local: false } } });
    expect(screen.getByTestId("chat-llm")).toHaveTextContent("(modelo remoto)");
    unmount();
    render(ChatMessage, { role: "assistant", content: "Erro: falhou", meta: {} });
    expect(screen.queryByTestId("chat-nota-painel")).toBeNull();
  });
});
