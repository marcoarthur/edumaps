import { describe, it, expect } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import ExecucaoPdde from "./ExecucaoPdde.svelte";

const INEP = 60716001;
const ROTA = `/api/gestor/${INEP}/pdde/execucao`;
const base = {
  codigo_inep: INEP, ano: 2024, anos: [2023, 2024],
  fontes: [
    { fonte: "pdde", recebido: 1500, recebido_fonte: true, previsto: 800, n_acoes: 1, executado: 300, n_executadas: 1, saldo: 1200 },
    { fonte: "fundeb", recebido: null, recebido_fonte: false, previsto: 200, n_acoes: 1, executado: null, n_executadas: 0, saldo: null },
  ],
  n_acoes_sem_custo: 1, n_acoes_sem_executado: 2, n_acoes_sem_prazo: 0, n_executado_sem_data: 0,
  saldo_parado: { valor: 500, desde: "202409", dias: 427 }, saldo_parado_dias: 120,
};

describe("ExecucaoPdde", () => {
  it("mostra por fonte, o 'sem fonte', as ações sem valor e o saldo parado", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json(base)));
    render(ExecucaoPdde, { inep: INEP });
    expect(await screen.findByRole("table", { name: "Recebido, planejado e executado em 2024" })).toBeInTheDocument();
    expect(screen.getByText("sem fonte")).toBeInTheDocument();
    expect(screen.getByText(/R\$\s*1\.200,00/)).toBeInTheDocument();
    expect(screen.getByText(/2 ações do ano sem o valor executado \(não contam como zero\)/)).toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent(/R\$\s*500,00 do PDDE recebidos desde 09\/2024 sem execução registrada no plano há 427 dias/);
  });

  it("troca o ano", async () => {
    let pedido = null;
    server.use(http.get(ROTA, ({ request }) => {
      pedido = new URL(request.url).searchParams.get("ano");
      return HttpResponse.json(pedido === "2023" ? { ...base, ano: 2023, fontes: [], saldo_parado: null } : base);
    }));
    render(ExecucaoPdde, { inep: INEP });
    const sel = await screen.findByRole("combobox");
    await fireEvent.change(sel, { target: { value: "2023" } });
    await waitFor(() => expect(pedido).toBe("2023"));
    expect(await screen.findByText(/Nenhum repasse nem ação com custo em 2023/)).toBeInTheDocument();
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
  });

  it("#743: sem ação PDDE no plano, o convite a registrar, sem saldo parado; o FNDE em dia no ano", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base, saldo_parado: null, acompanha_pdde: false, anos_fnde_em_dia: [2023, 2024] })));
    render(ExecucaoPdde, { inep: INEP });
    expect(await screen.findByTestId("convite-registrar")).toHaveTextContent(/não tem nenhuma ação com a fonte PDDE/);
    expect(screen.queryByRole("status")).not.toBeInTheDocument();
    expect(screen.getByTestId("fnde-em-dia")).toHaveTextContent(/prestação de contas de 2024 em dia/);
  });

  it("#743: quem acompanha o PDDE no plano não recebe o convite", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base, acompanha_pdde: true, anos_fnde_em_dia: [] })));
    render(ExecucaoPdde, { inep: INEP });
    expect(await screen.findByRole("status")).toBeInTheDocument();
    expect(screen.queryByTestId("convite-registrar")).not.toBeInTheDocument();
    expect(screen.queryByTestId("fnde-em-dia")).not.toBeInTheDocument();
  });

  it("#759: o convite tem o botão para registrar, com o plano vigente", async () => {
    server.use(http.get(ROTA, () => HttpResponse.json({ ...base, saldo_parado: null, acompanha_pdde: false, anos_fnde_em_dia: [], plano_vigente_id: 3 })));
    render(ExecucaoPdde, { inep: INEP });
    expect(await screen.findByTestId("registrar-pdde")).toHaveAttribute("href", "/gestor/planos/3?nova_acao=pdde");
    expect(screen.queryByText(/ainda não tem um plano de gestão vigente/)).not.toBeInTheDocument();
  });
});
