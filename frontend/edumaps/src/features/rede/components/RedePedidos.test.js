// #1031 (rodada OP, OP-05): os pedidos da rede às escolas.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within, fireEvent, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedePedidos from "./RedePedidos.svelte";
import RedeDocumentoPedidos from "./RedeDocumentoPedidos.svelte";

const DADOS = {
  hoje: "2026-12-21", resumo: { abertos: 1, escolas_sem_resposta: 2, atrasadas: 1 },
  pedidos: [{
    id: 7, titulo: "Ata do conselho", motivo: "Prestação ao Fundeb.", espera: "documento", espera_rotulo: "Pede um documento",
    prazo: "2026-12-30", prazo_original: "2026-12-20", criado_em: "2026-12-01", cancelado: 0, aberto: 1,
    totais: { escolas: 3, respondido: 1, respondido_com_atraso: 0, atrasado: 1, pendente: 1, sem_conta: 1 },
    escolas: [
      { cod_inep: 11, nome: "Escola Sem Conta", situacao: "atrasado", sem_conta: 1, respondido_em: null, resposta: null, documento: null },
      { cod_inep: 12, nome: "Escola Pendente", situacao: "pendente", sem_conta: 0, respondido_em: null, resposta: null, documento: null },
      { cod_inep: 13, nome: "Escola Feita", situacao: "respondido", sem_conta: 0, respondido_em: "2026-12-05", resposta: "Segue.", documento: { id: 4, nome: "ata.pdf" } },
    ],
  }],
};

describe("RedePedidos (#1031)", () => {
  let criado, cancelado;
  beforeEach(() => {
    criado = null; cancelado = false;
    server.use(
      http.get("/api/rede/pedidos", () => HttpResponse.json(DADOS)),
      http.post("/api/rede/pedidos", async ({ request }) => { criado = await request.json(); return HttpResponse.json({ id: 8 }, { status: 201 }); }),
      http.post("/api/rede/pedidos/:id/cancelar", () => { cancelado = true; return HttpResponse.json({ ok: 1 }); }),
    );
  });

  it("a frase e os totais por pedido; as escolas, quem deve primeiro", async () => {
    render(RedePedidos);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("1 pedido aberto; 2 escolas ainda não responderam.");
    expect(screen.getByTestId("rede-pedido-totais")).toHaveTextContent("1 de 3 responderam; 1 atrasada; 1 sem conta confirmada.");
    expect(screen.getByTestId("rede-pedido")).toHaveTextContent("(era 20/12/2026)");
    await fireEvent.click(screen.getByTestId("rede-pedido-escolas-abrir"));
    const esc = screen.getAllByTestId("rede-pedido-escola");
    expect(esc[0]).toHaveTextContent("Escola Sem Conta: Atrasado, sem conta confirmada");
    expect(esc[2]).toHaveTextContent("Baixar ata.pdf");
  });

  it("cria um pedido para todas as escolas e cancela com confirmação", async () => {
    render(RedePedidos);
    await screen.findByTestId("rede-pedido");
    await fireEvent.click(screen.getByRole("button", { name: /Fazer um pedido/ }));
    await fireEvent.input(screen.getByTestId("pedido-titulo"), { target: { value: "Número de turmas" } });
    await fireEvent.input(screen.getByTestId("pedido-motivo"), { target: { value: "Conferir o Censo." } });
    await fireEvent.input(screen.getByTestId("pedido-prazo"), { target: { value: "2027-01-15" } });
    await fireEvent.click(screen.getByTestId("pedido-criar"));
    await waitFor(() => expect(criado).toMatchObject({ titulo: "Número de turmas", motivo: "Conferir o Censo.", espera: "documento", prazo: "2027-01-15", escolas: "todas" }));
    await fireEvent.click(screen.getByTestId("rede-pedido-cancelar"));
    expect(cancelado).toBe(false);
    await fireEvent.click(screen.getByTestId("rede-pedido-confirmar-cancelar"));
    await waitFor(() => expect(cancelado).toBe(true));
  });

  it("o documento do conselho: só os totais", async () => {
    server.use(http.get("/api/rede/pedidos/conselho", () => HttpResponse.json({ ano: 2026, pedidos: 2, escolas_pedidas: 5, respondido: 3, respondido_com_atraso: 1, atrasado: 1, pendente: 0 })));
    render(RedeDocumentoPedidos);
    const s = await screen.findByText("Respondidos com atraso");
    expect(s.closest("tr")).toHaveTextContent("1 resposta");
    expect(screen.getByTestId("doc-pedidos")).toHaveTextContent("2 pedidos, 5 escolas pedidas");
  });
});
