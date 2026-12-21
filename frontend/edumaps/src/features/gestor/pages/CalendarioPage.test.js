// #1029 (rodada OP, OP-03): o calendário da escola.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import CalendarioPage from "./CalendarioPage.svelte";

const DADOS = {
  escola: { cod_inep: 52091627, nome: "Escola Teste" },
  hoje: "2094-03-10", de: "2094-03-01", ate: "2094-04-30",
  atrasados: [
    { id: "acao-3", tipo: "acao", data: "2094-03-05", titulo: "Consertar o portão", situacao: "atrasado", link: "/gestor/planos/1", detalhe: "Plano: Plano 2094" },
  ],
  itens: [
    { id: "acao-1", tipo: "acao", data: "2094-03-12", titulo: "Comprar material", situacao: "vence_em_breve", link: "/gestor/planos/1" },
    { id: "adesao-2", tipo: "adesao", data: "2094-03-15", fim: "2094-03-25", titulo: "Adesão: Água e Campo", situacao: "janela", link: "/gestor/dinheiro" },
    { id: "reuniao-9", tipo: "reuniao", data: "2094-03-18", hora: "19:00", titulo: "Reunião: Conselho escolar", situacao: "evento", link: "/gestor/reunioes/9" },
  ],
  resumo: { atrasados: 1, vencem_7_dias: 1, prazos_no_mes: 2,
    proximo: { id: "acao-1", data: "2094-03-12", titulo: "Comprar material", link: "/gestor/planos/1" } },
};

describe("CalendarioPage (#1029)", () => {
  let pedidos;
  beforeEach(() => {
    pedidos = [];
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })),
      http.get("/api/gestor/:inep/calendario", ({ request }) => {
        pedidos.push(new URL(request.url).searchParams.toString());
        return HttpResponse.json(DADOS);
      }),
    );
  });

  it("abre com a frase-resposta: os atrasados com o link e o próximo prazo", async () => {
    render(CalendarioPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("1 prazo está atrasado. Este mês vencem 2 prazos.");
    const itens = screen.getAllByTestId("resposta-item");
    expect(itens[0]).toHaveTextContent("Consertar o portão (venceu em 05/03)");
    expect(within(itens[0]).getByRole("link", { name: "Abrir" })).toHaveAttribute("href", "/gestor/planos/1");
    expect(itens[1]).toHaveTextContent("Próximo prazo: Comprar material, sexta, 12 de março");
  });

  it("a lista: os atrasados no alto e o resto por semana, cada um com a situação em palavras", async () => {
    render(CalendarioPage);
    const atrasados = await screen.findByTestId("calendario-atrasados");
    expect(within(atrasados).getByText("Consertar o portão")).toBeInTheDocument();
    const semanas = screen.getAllByTestId("calendario-semana");
    expect(semanas.map((s) => s.querySelector("h3").textContent)).toEqual(["Semana de 8 a 14 de março", "Semana de 15 a 21 de março"]);
    const itens = within(semanas[1]).getAllByTestId("calendario-item");
    expect(itens[0]).toHaveTextContent("15/03 a 25/03");
    expect(itens[0]).toHaveTextContent("Período");
    expect(itens[1]).toHaveTextContent("18/03, 19:00");
    expect(within(itens[1]).getByRole("link")).toHaveAttribute("href", "/gestor/reunioes/9");
    expect(within(semanas[0]).getByTestId("calendario-situacao")).toHaveTextContent("Vence em breve");
  });

  it("o filtro esconde um tipo, e os meses mudam o período pedido", async () => {
    render(CalendarioPage);
    await screen.findByTestId("calendario-filtro");
    expect(pedidos[0]).toMatch(/^de=\d{4}-\d{2}-01&ate=\d{4}-\d{2}-\d{2}$/);
    await fireEvent.click(screen.getByLabelText("Reuniões"));
    expect(screen.queryByText("Reunião: Conselho escolar")).toBeNull();
    expect(screen.getByText("Comprar material")).toBeInTheDocument();
    await fireEvent.click(screen.getByTestId("calendario-proximo"));
    await screen.findByText("Voltar a este mês");
    expect(pedidos).toHaveLength(2);
    expect(pedidos[1]).not.toBe(pedidos[0]);
  });

  it("sem nada no período, diz isso", async () => {
    server.use(http.get("/api/gestor/:inep/calendario", () =>
      HttpResponse.json({ ...DADOS, atrasados: [], itens: [], resumo: { atrasados: 0, prazos_no_mes: 0 } })));
    render(CalendarioPage);
    expect(await screen.findByTestId("calendario-vazio")).toHaveTextContent("Nada vence nem acontece nestes meses.");
    expect(screen.getByTestId("resposta-frase")).toHaveTextContent("Nada vence este mês e nada está atrasado.");
  });

  it("a conta de outra escola recebe o recado", async () => {
    server.use(http.get("/api/gestor/:inep/calendario", () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(CalendarioPage);
    expect(await screen.findByText("Esta página é da conta da escola.")).toBeInTheDocument();
  });
});
