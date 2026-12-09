import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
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
    expect(screen.getByText(/1 inadimplente\(s\), 1 com pagamento suspenso e 2 com pendência atual/)).toBeInTheDocument();
    expect(screen.getByRole("table", { name: "Escolas com pendência no PDDE" })).toHaveTextContent("EMEF Rede Um");
  });

  it("#762: a pendência diz se é da escola (UEx) ou da rede (EEx), com o exercício", async () => {
    render(RedePddePrestacao);
    const alerta = await screen.findByTestId("alerta-eex");
    expect(alerta).toHaveTextContent(/1 escola\(s\) com pendência da EEx\/EM.*no exercício 2025.*é da rede, não da escola/);
    expect(screen.getByText(/1 da escola, a UEx; 1 da rede, a EEx\/EM/)).toBeInTheDocument();
    const t = screen.getByRole("table", { name: "Escolas com pendência no PDDE" });
    const um = within(t).getByText("EMEF Rede Um").closest("tr");
    expect(um).toHaveTextContent("há pendência da escola (UEx), exercício 2025");
    const dois = within(t).getByText("EMEF Rede Dois").closest("tr");
    expect(dois).toHaveTextContent("há pendência da rede (EEx/EM), exercício 2025");
    await fireEvent.change(screen.getByLabelText("Mostrar escolas"), { target: { value: "eex" } });
    expect(within(t).queryByText("EMEF Rede Um")).not.toBeInTheDocument();
    expect(within(t).getByText("EMEF Rede Dois")).toBeInTheDocument();
    await fireEvent.change(screen.getByLabelText("Mostrar escolas"), { target: { value: "uex" } });
    expect(within(t).getByText("EMEF Rede Um")).toBeInTheDocument();
    expect(within(t).queryByText("EMEF Rede Dois")).not.toBeInTheDocument();
  });

  it("#788: o PDDE devido e o pago pelo dono da pendência, com o aviso", async () => {
    render(RedePddePrestacao);
    expect(await screen.findByTestId("alerta-eex-valor")).toHaveTextContent(/1 escola\(s\) com pendência da prefeitura: R\$\s*3\.500,00 devidos em 2025, nada pago\./);
    const r = screen.getByTestId("pdde-retido");
    expect(within(r).getByTestId("retido-eex")).toHaveTextContent(/pendência da prefeitura \(EEx\/EM\)\s*1\s*R\$\s*3\.500,00\s*R\$\s*0,00\s*R\$\s*3\.500,00/);
    expect(within(r).queryByTestId("retido-sem")).not.toBeInTheDocument();
    expect(screen.getByTestId("retido-aviso")).toHaveTextContent(/não publica o motivo.*pdde-retido-v2/);
    const t = screen.getByRole("table", { name: "Escolas com pendência no PDDE" });
    expect(within(t).getByText("EMEF Rede Dois").closest("tr")).toHaveTextContent(/devido R\$\s*3\.500,00, pago R\$\s*0,00/);
  });

  it("#758: os prazos no exercício corrente e a situação no FNDE no último exercício com dado", async () => {
    render(RedePddePrestacao);
    expect(await screen.findByText(/Situação das escolas no FNDE \(2025\)/)).toBeInTheDocument();
    expect(screen.getByLabelText("Exercício dos prazos")).toHaveValue(String(new Date().getFullYear()));
    await fireEvent.change(screen.getByLabelText("Exercício no FNDE"), { target: { value: "2024" } });
    expect(await screen.findByText(/Situação das escolas no FNDE \(2024\)/)).toBeInTheDocument();
  });
});
