import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedePddePrestacao from "./RedePddePrestacao.svelte";

describe("RedePddePrestacao", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("informa os prazos e mostra a situação das escolas no FNDE", async () => {
    render(RedePddePrestacao);
    expect(await screen.findByText(/ALTA FLORESTA D'OESTE — rede Municipal/)).toBeInTheDocument();
    await fireEvent.input(screen.getByLabelText("Execução até"), { target: { value: "2026-10-31" } });
    await fireEvent.input(screen.getByLabelText("Prestação de contas da UEx até"), { target: { value: "2026-12-31" } });
    await fireEvent.click(screen.getByRole("button", { name: "Salvar prazos" }));
    expect(await screen.findByRole("status")).toHaveTextContent(/Prazos de ALTA FLORESTA D'OESTE salvos/);
    expect(screen.getByText(/1 inadimplente\(s\), 1 com pagamento suspenso e 1 com pendência atual/)).toBeInTheDocument();
    expect(screen.getByRole("table", { name: "Escolas com pendência no PDDE" })).toHaveTextContent("EMEF Rede Um");
  });

  it("#758: os prazos no exercício corrente e a situação no FNDE no último exercício com dado", async () => {
    render(RedePddePrestacao);
    expect(await screen.findByText(/Situação das escolas no FNDE \(2025\)/)).toBeInTheDocument();
    expect(screen.getByLabelText("Exercício dos prazos")).toHaveValue(String(new Date().getFullYear()));
    await fireEvent.change(screen.getByLabelText("Exercício no FNDE"), { target: { value: "2024" } });
    expect(await screen.findByText(/Situação das escolas no FNDE \(2024\)/)).toBeInTheDocument();
  });
});
