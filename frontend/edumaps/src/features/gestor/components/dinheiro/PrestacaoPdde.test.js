import { describe, it, expect } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import PrestacaoPdde from "./PrestacaoPdde.svelte";

const INEP = 60717001;
const ROTA = `/api/gestor/${INEP}/pdde/prestacao`;
const base = {
  codigo_inep: INEP, escola: "A Escola", ano: 2024, anos: [2023, 2024],
  calendario: { informado: true, prazo_execucao: "2024-10-31", prazo_prestacao: "2024-12-31", definido_em: "2024-03-01", situacao: "vencido", dias_para_prestacao: -700 },
  recebido: { total: 1500, ligada: 1, meses: [] }, executado: 500,
  checklist: [
    { item: "execucao", rotulo: "Execução registrada nas ações PDDE", ok: false, total: 3, feitos: 2, detalhe: "2 de 3 ações PDDE do ano com o valor e a data da execução." },
    { item: "ata", rotulo: "Ata de aprovação do conselho escolar", ok: true, total: 1, feitos: 1, detalhe: "Ata ligada a uma ação PDDE: Conselho (2024-12-05)." },
    { item: "saldo", rotulo: "Saldo estimado a reprogramar ou devolver", ok: true, total: 1, feitos: 1, valor: 1000, detalhe: "não é o saldo bancário." },
  ],
  completo: false, acoes: [], aviso: "O EduMaps não envia nada ao FNDE: o relatório é um apoio.",
  adimplencia: { fonte: true, situacao: [{ programa: "PDDE", programa_rotulo: "PDDE Básico", situacao_uex: "Inadimplente", suspensao_uex: true }],
    pendencia_atual: ["UEx: Há pendência de prestação de contas."], pendencia_uex: true, pendencia_eex: false, pendencia_exercicio: 2024, data_carga: "2026-12-02", nota: "Retratos diferentes." },
};

describe("PrestacaoPdde", () => {
  it("mostra o calendário, a situação no FNDE, o checklist e o aviso", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json(base)));
    render(PrestacaoPdde, { inep: INEP });
    expect(await screen.findByText("Prestação de contas do PDDE")).toBeInTheDocument();
    expect(await screen.findByText("31/12/2024")).toBeInTheDocument();
    expect(screen.getByText("O prazo informado pela rede já passou.")).toBeInTheDocument();
    expect(screen.getByText(/PDDE Básico em 2024/)).toHaveTextContent(/Inadimplente, com o pagamento suspenso/);
    expect(screen.getByText("UEx: Há pendência de prestação de contas.")).toBeInTheDocument();
    // #762: de quem é a pendência e de que exercício
    expect(screen.getByTestId("pendencia-dono")).toHaveTextContent("Da escola (UEx): a associação precisa prestar contas.");
    expect(screen.getByText(/Pendência no relatório por escola do FNDE \(exercício 2024\)/)).toBeInTheDocument();
    expect(screen.getByText(/Execução registrada nas ações PDDE — falta/)).toBeInTheDocument();
    expect(screen.getByText(/Saldo estimado a reprogramar ou devolver: R\$\s*1\.000,00/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Relatório (imprimir ou PDF)" })).toHaveAttribute("href", "/gestor/dinheiro/prestacao?ano=2024");
    expect(screen.getByRole("note")).toHaveTextContent(/não envia nada ao FNDE/);
  });

  it("sem prazo da rede e sem dado do FNDE", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base,
      calendario: { informado: false, situacao: "nao_informado" },
      adimplencia: { fonte: false, situacao: [], pendencia_atual: [] } })));
    render(PrestacaoPdde, { inep: INEP });
    expect(await screen.findByText(/A rede ainda não informou o prazo/)).toBeInTheDocument();
    expect(screen.getByText(/Não há dado do FNDE \(PDDE Info\) para esta escola/)).toBeInTheDocument();
  });

  it("troca o exercício", async () => {
    let pedido = null;
    server.use(http.get(ROTA, ({ request }) => {
      pedido = new URL(request.url).searchParams.get("ano");
      return HttpResponse.json({ ...base, ano: pedido ? Number(pedido) : 2024 });
    }));
    render(PrestacaoPdde, { inep: INEP });
    await fireEvent.change(await screen.findByRole("combobox"), { target: { value: "2023" } });
    await waitFor(() => expect(pedido).toBe("2023"));
  });

  it("#759: o item que falta leva ao plano; a execução, ao formulário com a fonte PDDE", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base, plano_vigente_id: 7 })));
    render(PrestacaoPdde, { inep: INEP });
    expect(await screen.findByTestId("checklist-registrar")).toHaveAttribute("href", "/gestor/planos/7?nova_acao=pdde");
    expect(screen.queryByTestId("checklist-ata")).not.toBeInTheDocument();   // a ata está ok
  });

  it("#759: sem plano vigente, o link vai à lista de planos", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base, plano_vigente_id: null })));
    render(PrestacaoPdde, { inep: INEP });
    expect(await screen.findByTestId("checklist-registrar")).toHaveAttribute("href", "/gestor/planos");
  });
});
