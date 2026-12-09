// #818 (DW-01): a resposta do Assistente diz quem respondeu (modelo local ou
// remoto) e que os painéis são a referência, com o link do painel da escola.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import ChatMessage from "./ChatMessage.svelte";
import { extractLlm, avisoLlm } from "../api/chatApi.js";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default;
  return { BarChartGrouped: stub, LineChart: stub, RadarChart: stub, DonutChart: stub };
});

describe("quem respondeu (#818)", () => {
  it("extractLlm: o Ollama é local; arrays do R viram escalares; mock e vazio, nada", () => {
    expect(extractLlm({ llm: { provider: ["ollama"], model: ["qwen3.5:9b"] } })).toEqual({ provider: "ollama", model: "qwen3.5:9b", local: true, motivo: "" });
    expect(extractLlm({ llm: { provider: "gemini", model: "gemini-flash-lite-latest" } })).toEqual({ provider: "gemini", model: "gemini-flash-lite-latest", local: false, motivo: "" });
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

  it("o aviso: só quando o automático escolheu, com o modelo, o provedor e o porquê", () => {
    const llm = (provider, model, motivo) => ({ provider, model, local: provider === "ollama", motivo });
    expect(avisoLlm(llm("ollama", "qwen3.5:9b", "auto: ollama disponível"))).toBe(
      "Resposta gerada por qwen3.5:9b (Ollama, modelo local): no modo automático, o modelo local é usado quando está disponível; o provedor remoto fica de reserva.");
    expect(avisoLlm(llm("gemini", "gemini-flash-lite-latest", "auto: ollama fora do ar em http://x:11434 (refused); usando o remoto")))
      .toMatch(/^Resposta gerada por gemini-flash-lite-latest \(Gemini, modelo remoto\): o modelo local estava fora do ar/);
    expect(avisoLlm(llm("gemini", "g", "auto: modelo qwen3.5:9b ausente no Ollama em h; usando o remoto"))).toMatch(/não tem o modelo configurado/);
    expect(avisoLlm(llm("gemini", "g", "auto: o Ollama falhou na chamada (timeout); refeito no remoto"))).toMatch(/foi refeita no provedor remoto/);
    expect(avisoLlm(llm("gemini", "g", "painel: gemini"))).toBeNull();
    expect(avisoLlm(llm("ollama", "q", "ambiente: ollama"))).toBeNull();
    expect(avisoLlm(null)).toBeNull();
    expect(extractLlm({ llm: { provider: ["ollama"], model: ["q"], motivo: ["auto: ollama disponível"] } }).motivo).toBe("auto: ollama disponível");
  });
});
