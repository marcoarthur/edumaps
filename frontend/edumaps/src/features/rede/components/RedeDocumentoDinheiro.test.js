import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { setApiToken } from "@/shared/api/client.js";
import { server } from "../../../mocks/server.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeDocumentoDinheiro from "./RedeDocumentoDinheiro.svelte";

describe("RedeDocumentoDinheiro (#763)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("os repasses do último ano, a execução, os mínimos e as pendências no FNDE, com as fontes", async () => {
    render(RedeDocumentoDinheiro);
    const rep = await screen.findByRole("table", { name: "Repasses de 2025: rede Municipal de ALTA FLORESTA D'OESTE" });
    expect(rep).toHaveTextContent("Complementação da União ao Fundeb");
    expect(rep).toHaveTextContent(/R\$\s*1\.100,00/);
    expect(screen.getByText("Repasses federais ao município (CGU).")).toBeInTheDocument();

    expect(await screen.findByRole("table", { name: "Execução da educação de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    expect(screen.getByRole("table", { name: "Mínimos legais da educação de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    expect(screen.getByText(/não a auditoria/)).toBeInTheDocument();

    expect(await screen.findByTestId("doc-alerta-eex")).toHaveTextContent(/1 escola\(s\) com pendência da EEx\/EM.*no exercício 2025/);
    const pend = screen.getByRole("table", { name: "Escolas com pendência no FNDE" });
    expect(within(pend).getByText("EMEF Rede Dois").closest("tr")).toHaveTextContent("há pendência da rede (EEx/EM), exercício 2025");
    // #788: o devido e o pago
    expect(screen.getByTestId("doc-alerta-eex-valor")).toHaveTextContent(/R\$\s*3\.500,00 devidos em 2025, nada pago/);
    expect(within(pend).getByText("EMEF Rede Dois").closest("tr")).toHaveTextContent(/devido R\$\s*3\.500,00/);
    expect(screen.getByTestId("retido-eex")).toBeInTheDocument();
    expect(screen.getByText(/Fonte: PDDE Info \(FNDE\)/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "/municipio/dinheiro?codigo_ibge=1100015" })).toHaveAttribute("href", "/municipio/dinheiro?codigo_ibge=1100015");
  });

  it("um bloco com erro não derruba os outros", async () => {
    server.use(http.get("/api/rede/dinheiro/execucao", () => HttpResponse.json({ error: "x" }, { status: 500 })));
    render(RedeDocumentoDinheiro);
    expect(await screen.findByText("Não foi possível carregar a execução orçamentária.")).toBeInTheDocument();
    expect(await screen.findByRole("table", { name: "Repasses de 2025: rede Municipal de ALTA FLORESTA D'OESTE" })).toBeInTheDocument();
    expect(await screen.findByTestId("doc-alerta-eex")).toBeInTheDocument();
  });
});
