import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeExecucao from "./RedeExecucao.svelte";

describe("RedeExecucao (#720)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("o exercício fechado: a tabela por subfunção, o total e os alertas com ícone e rótulo", async () => {
    render(RedeExecucao);
    const t = await screen.findByRole("table", { name: "Execução da educação de ALTA FLORESTA D'OESTE" });
    const linhas = within(t).getAllByRole("rowheader").map((r) => r.textContent.replace(/[\d,]+% da dotação da Educação$/, "").trim());
    expect(linhas).toEqual(["Ensino Fundamental", "Educação Infantil", "Educação de Jovens e Adultos", "Educação (total)"]);
    expect(screen.getByRole("heading", { name: /exercício 2025, fechado/ })).toBeInTheDocument();
    const alertas = screen.getByRole("list", { name: /Alertas da execução/ });
    expect(alertas).toHaveTextContent("Execução baixa");
    expect(alertas).toHaveTextContent("pagou 66,7% da dotação atualizada (abaixo de 70%)");
    expect(alertas).toHaveTextContent("Execução nula");
    expect(t).toHaveTextContent("80,0%");
    expect(screen.getByText(/não a auditoria/)).toBeInTheDocument();
  });

  it("#721: os mínimos legais contra o mínimo legal, com o não declarado", async () => {
    render(RedeExecucao);
    const t = await screen.findByRole("table", { name: "Mínimos legais da educação de ALTA FLORESTA D'OESTE" });
    expect(within(t).getAllByRole("rowheader").map((r) => r.textContent.trim())).toEqual([
      "Manutenção e desenvolvimento do ensino (MDE)", "Fundeb na remuneração dos profissionais da educação",
      "Complementação VAAT na educação infantil", "Complementação VAAT em despesas de capital"]);
    expect(t).toHaveTextContent("24,1%");
    expect(t).toHaveTextContent("não declarado");
    expect(t).toHaveTextContent("✓ Cumpre");
    expect(screen.getByRole("list", { name: /Alertas dos mínimos/ })).toHaveTextContent("abaixo do mínimo legal de 25%");
    expect(screen.getByText(/Não é a verificação legal/)).toBeInTheDocument();
    expect(screen.getByText(/Os mínimos legais \(MDE, Fundeb 70%, VAAT\) deste ente não estão carregados/)).toBeInTheDocument();
  });

  it("#745: a série dos mínimos com a margem e a marca na margem", async () => {
    render(RedeExecucao);
    const serie = await screen.findByRole("table", { name: "Mínimos legais de ALTA FLORESTA D'OESTE por exercício" });
    expect(serie).toHaveTextContent("27,4%");
    expect(serie).toHaveTextContent("+2,4 p.p.");
    expect(serie).toHaveTextContent("-0,9 p.p. ⛔");
    expect(serie).toHaveTextContent("⚠️ na margem");
    expect(screen.getByRole("list", { name: /Mínimos na margem/ })).toHaveTextContent(/Não é descumprimento/);
  });

  it("#746: o peso da subfunção e a nota do pago acima da dotação", async () => {
    render(RedeExecucao);
    const t = await screen.findByRole("table", { name: /Execução da educação de ALTA FLORESTA/ });
    expect(t).toHaveTextContent("60,0% da dotação da Educação");
    expect(screen.getByTestId("nota-acima")).toHaveTextContent(/não gasto acima do orçado/);
  });

  it("o ente sem dado diz que não há, sem zero", async () => {
    render(RedeExecucao);
    expect(await screen.findByText(/Sem a execução deste ente carregada/)).toBeInTheDocument();
    expect(screen.getByText(/Estado \(RO\)/)).toBeInTheDocument();
  });

  it("o ano em curso: até o bimestre, pago sem fonte e sem alerta", async () => {
    render(RedeExecucao);
    const sel = await screen.findByLabelText("Exercício");
    await fireEvent.change(sel, { target: { value: "2026" } });
    expect(await screen.findByRole("heading", { name: /2026, até o 4º bimestre/ })).toBeInTheDocument();
    const t = screen.getByRole("table", { name: /Execução da educação de ALTA FLORESTA/ });
    expect(t).toHaveTextContent("sem fonte");
    expect(screen.queryByRole("list", { name: /Alertas da execução/ })).not.toBeInTheDocument();
    expect(screen.getByText(/os alertas só valem para o exercício fechado/)).toBeInTheDocument();
    expect(screen.queryByRole("list", { name: /Alertas dos mínimos/ })).not.toBeInTheDocument();
    expect(screen.getByText(/o percentual é parcial e não gera alerta/)).toBeInTheDocument();
  });
});
