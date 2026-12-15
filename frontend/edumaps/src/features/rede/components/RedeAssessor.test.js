import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import * as api from "../api/redeApi.js";
import RedeAssessor from "./RedeAssessor.svelte";

describe("RedeAssessor (#859)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("a tabela por escola e sinal com o desfecho, os filtros e o detalhe com o motivo da escola", async () => {
    render(RedeAssessor);
    const t = await screen.findByRole("table", { name: "Apontes do assessor nas escolas da rede" });
    const linhas = () => within(t).getAllByRole("rowheader").map((r) => `${r.textContent.trim()}|${r.nextElementSibling.textContent.trim()}`);
    expect(linhas()).toEqual([
      "EMEF Rede Um|PDDE sem gasto registrado no plano",
      "EMEF Rede Um|Pendência no FNDE",
      "EMEF Rede Dois|PDDE sem gasto registrado no plano",
    ]);
    expect(screen.getByText(/3 aponte\(s\) em 2 escola\(s\): 1 que a escola ainda não viu, 1 sem resposta/)).toBeInTheDocument();
    expect(screen.getByText(/A rede só lê: o desfecho e o motivo são da escola/)).toBeInTheDocument();

    await fireEvent.click(screen.getByLabelText("Só sem resposta ou não vistos"));
    expect(linhas()).toEqual(["EMEF Rede Um|Pendência no FNDE", "EMEF Rede Dois|PDDE sem gasto registrado no plano"]);
    await fireEvent.click(screen.getByLabelText("Só sem resposta ou não vistos"));

    await fireEvent.change(screen.getByLabelText("Sinal"), { target: { value: "pdde_sem_registro" } });
    expect(linhas()).toHaveLength(2);

    const um = within(t).getAllByRole("rowheader").find((r) => r.textContent.includes("Rede Um")).closest("tr");
    await fireEvent.click(within(um).getByRole("button", { name: "Ver apontes" }));
    const lista = screen.getByRole("list", { name: "Apontes de EMEF Rede Um" });
    expect(lista).toHaveTextContent("A escola recebeu R$ 1.000,00 do PDDE em 2025");
    expect(lista).toHaveTextContent("dispensado: “Os gastos estão no caderno da APM”");
  });

  it("#895: o resumo por sinal, os totais que acompanham o filtro e de quem é a pendência", async () => {
    render(RedeAssessor);
    const resumo = await screen.findByRole("table", { name: "Resumo por sinal" });
    const linhas = within(resumo).getAllByRole("rowheader").map((r) =>
      [...r.closest("tr").children].map((c) => c.textContent.trim()).join("|"));
    expect(linhas).toEqual(["PDDE sem gasto registrado no plano|2|1|Filtrar", "Pendência no FNDE|1|1|Filtrar"]);
    expect(screen.getByTestId("assessor-pendencia-rede")).toHaveTextContent("1 escola com pendência no FNDE em aberto: 1 da escola (UEx).");
    const pend = within(resumo).getAllByRole("rowheader").find((r) => r.textContent === "Pendência no FNDE").closest("tr");
    await fireEvent.click(within(pend).getByRole("button", { name: "Filtrar" }));
    expect(screen.getByTestId("assessor-totais")).toHaveTextContent("No filtro: 1 aponte(s) em 1 escola(s): 0 que a escola ainda não viu, 1 sem resposta");
    const t = screen.getByRole("table", { name: "Apontes do assessor nas escolas da rede" });
    expect(within(t).getAllByRole("rowheader")).toHaveLength(1);
    await fireEvent.click(within(pend).getByRole("button", { name: "Ver todos" }));
    expect(screen.getByTestId("assessor-totais")).toHaveTextContent(/^3 aponte\(s\) em 2 escola\(s\)/);
  });

  it("o aviso do prazo não informado, com o link para informar (AS-05)", async () => {
    render(RedeAssessor);
    const aviso = await screen.findByTestId("assessor-sem-prazo");
    expect(aviso).toHaveTextContent("Sem prazo da prestação de contas de 2026 informado para a rede Municipal de Porto Velho");
    expect(aviso).toHaveTextContent("o aviso às escolas usa o fim do exercício");
    expect(within(aviso).getByRole("link", { name: "Informar o prazo" })).toHaveAttribute("href", "#rede-pdde-prestacao");
  });

  it("sem vínculo sem prazo, sem aviso", async () => {
    server.use(http.get("/api/rede/assessor", () => HttpResponse.json({
      ano: 2026, versao: "assessor-v1", n_escolas: 0, aviso: "x", sem_prazo: [],
      totais: { apontes: 0, virou_acao: 0, virou_necessidade: 0, dispensado: 0, sem_resposta: 0, nao_vista: 0, resolvido: 0 },
      linhas: [], apontes: [],
    })));
    render(RedeAssessor);
    expect(await screen.findByText("Nenhum aponte nas escolas da rede.")).toBeInTheDocument();
    expect(screen.queryByTestId("assessor-sem-prazo")).not.toBeInTheDocument();
  });

  it("o CSV", async () => {
    const spy = vi.spyOn(api, "baixarRedeAssessorCsv").mockResolvedValue();
    render(RedeAssessor);
    await screen.findByRole("table", { name: "Apontes do assessor nas escolas da rede" });
    await fireEvent.click(screen.getByRole("button", { name: "Baixar CSV" }));
    expect(spy).toHaveBeenCalled();
  });

  it("erro na API", async () => {
    server.use(http.get("/api/rede/assessor", () => HttpResponse.json({ error: "x" }, { status: 500 })));
    render(RedeAssessor);
    expect(await screen.findByText("Não foi possível carregar os apontes das escolas.")).toBeInTheDocument();
  });
});
