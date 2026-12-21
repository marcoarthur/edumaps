// #1029: o calendário da rede: os prazos dela e as ações das escolas por dia.
import { describe, it, expect } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedeCalendario from "./RedeCalendario.svelte";

describe("RedeCalendario (#1029)", () => {
  it("os prazos da rede, as ações por dia e as escolas com atraso", async () => {
    server.use(http.get("/api/rede/calendario", () => HttpResponse.json({
      hoje: "2094-03-10", de: "2094-03-01", ate: "2094-04-30",
      atrasados: [],
      itens: [{ id: "pdde_execucao-2093", tipo: "pdde_execucao", data: "2094-03-31", titulo: "Prazo de execução do PDDE (2093)",
        situacao: "vence_em_breve", link: "/rede/dinheiro", detalhe: "Prazo informado pela rede." }],
      acoes_por_dia: [{ data: "2094-03-12", acoes: 2, escolas: [{ cod_inep: 1, nome: "Escola A", acoes: 1 }, { cod_inep: 2, nome: "Escola B", acoes: 1 }] }],
      escolas_com_atrasos: [{ cod_inep: 1, nome: "Escola A", acoes: 1, desde: "2094-03-05" }],
      resumo: { atrasados: 0, acoes_no_periodo: 2, escolas_com_atrasos: 1 },
    })));
    render(RedeCalendario);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("2 ações das escolas vencem no período; 1 escola tem ações atrasadas.");
    expect(screen.getAllByTestId("resposta-item")[0]).toHaveTextContent("Prazo de execução do PDDE (2093): vence em 31/03");
    expect(within(screen.getByTestId("secao-cal-rede-prazos")).getByText("Prazo de execução do PDDE (2093)")).toBeInTheDocument();
    expect(screen.getByTestId("cal-rede-dia")).toHaveTextContent(/sexta, 12 de março\s*2 ações:\s*Escola A \(1\); Escola B \(1\)/);
    expect(screen.getByTestId("cal-rede-atrasos")).toHaveTextContent("Escola A: 1 ação atrasada, a mais antiga de 05/03.");
    expect(document.body).not.toHaveTextContent("Comprar material");
  });

  it("sem prazo informado, diz onde informar", async () => {
    server.use(http.get("/api/rede/calendario", () => HttpResponse.json({
      hoje: "2094-03-10", de: "2094-03-01", ate: "2094-04-30", atrasados: [], itens: [], acoes_por_dia: [], escolas_com_atrasos: [],
      resumo: { atrasados: 0, acoes_no_periodo: 0, escolas_com_atrasos: 0 } })));
    render(RedeCalendario);
    expect(await screen.findByTestId("calendario-vazio")).toHaveTextContent("se informam na página do dinheiro da rede");
    expect(screen.getByTestId("resposta-frase")).toHaveTextContent("Nenhuma ação das escolas vence no período; nenhuma escola tem ação atrasada.");
  });
});
