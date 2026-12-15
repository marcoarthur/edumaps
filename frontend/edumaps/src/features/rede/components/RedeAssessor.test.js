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
    expect(screen.getByText(/3 aponte\(s\) em 2 escola\(s\): 1 que a escola ainda não viu, 0 em escola sem conta confirmada, 1 sem resposta/)).toBeInTheDocument();
    expect(screen.getByText(/A rede só lê: o desfecho e o motivo são da escola/)).toBeInTheDocument();

    await fireEvent.click(screen.getByLabelText("Só sem resposta, não vistos ou sem conta"));
    expect(linhas()).toEqual(["EMEF Rede Um|Pendência no FNDE", "EMEF Rede Dois|PDDE sem gasto registrado no plano"]);
    await fireEvent.click(screen.getByLabelText("Só sem resposta, não vistos ou sem conta"));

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
    expect(screen.getByTestId("assessor-totais")).toHaveTextContent("No filtro: 1 aponte(s) em 1 escola(s): 0 que a escola ainda não viu, 0 em escola sem conta confirmada, 1 sem resposta");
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

  it("#898: o aponte em escola sem conta confirmada, à parte do não visto", async () => {
    server.use(http.get("/api/rede/assessor", () => HttpResponse.json({
      ano: 2026, versao: "assessor-v8", n_escolas: 1, aviso: "x", sem_prazo: [], por_sinal: [],
      leitura: { escolas_sem_leitura: 0, mais_antiga: "2026-12-15T08:00", mais_recente: "2026-12-15T08:00", atualizando: false },
      totais: { apontes: 1, virou_acao: 0, virou_necessidade: 0, dispensado: 0, sem_resposta: 0, nao_vista: 0, sem_conta: 1, resolvido: 0 },
      linhas: [{ cod_inep: 1, escola: "E", sinal: "s", rotulo: "S", apontes: 1, virou_acao: 0, virou_necessidade: 0, dispensado: 0,
                 sem_resposta: 0, nao_vista: 0, sem_conta: 1, resolvido: 0, pendente: true }],
      apontes: [],
    })));
    render(RedeAssessor);
    const t = await screen.findByRole("table", { name: "Apontes do assessor nas escolas da rede" });
    const cel = [...within(t).getByRole("rowheader", { name: "E" }).closest("tr").children].map((c) => c.textContent.trim());
    expect(cel.slice(2, 5)).toEqual(["0", "1", "0"]);
    expect(screen.getByTestId("assessor-totais")).toHaveTextContent("1 em escola sem conta confirmada");
  });

  it("#899: de quando é a leitura e o atualizar agora, que acompanha o job até terminar", async () => {
    vi.useFakeTimers({ shouldAdvanceTime: true });
    let leituras = 0;
    let pedidos = 0;
    server.use(
      http.get("/api/rede/assessor", () => {
        leituras += 1;
        return HttpResponse.json({
          ano: 2026, versao: "assessor-v8", n_escolas: 1, aviso: "x", sem_prazo: [], por_sinal: [], linhas: [], apontes: [],
          totais: { apontes: 0, virou_acao: 0, virou_necessidade: 0, dispensado: 0, sem_resposta: 0, nao_vista: 0, sem_conta: 0, resolvido: 0 },
          leitura: { escolas_sem_leitura: 0, mais_antiga: "2026-12-14T07:05", mais_recente: "2026-12-15T09:30", atualizando: pedidos > 0 && leituras < 3 },
        });
      }),
      http.post("/api/rede/assessor/atualizar", () => {
        pedidos += 1;
        return HttpResponse.json({ ok: 1, job_id: 9, ja_pendente: 0 }, { status: 202 });
      }),
    );
    try {
      render(RedeAssessor);
      const l = await screen.findByTestId("assessor-leitura");
      expect(l).toHaveTextContent("de 14/12/2026 07:05 a 15/12/2026 09:30");
      await fireEvent.click(screen.getByTestId("assessor-atualizar"));
      expect(await screen.findByTestId("assessor-atualizando")).toBeInTheDocument();
      expect(pedidos).toBe(1);
      await vi.advanceTimersByTimeAsync(5000);
      await vi.advanceTimersByTimeAsync(5000);
      await vi.waitFor(() => expect(screen.queryByTestId("assessor-atualizando")).not.toBeInTheDocument());
      expect(screen.getByTestId("assessor-atualizar")).toBeInTheDocument();
    } finally {
      vi.useRealTimers();
    }
  });

  it("erro na API", async () => {
    server.use(http.get("/api/rede/assessor", () => HttpResponse.json({ error: "x" }, { status: 500 })));
    render(RedeAssessor);
    expect(await screen.findByText("Não foi possível carregar os apontes das escolas.")).toBeInTheDocument();
  });
});
