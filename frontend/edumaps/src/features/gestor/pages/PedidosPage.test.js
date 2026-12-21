// #1031 (rodada OP, OP-05): os pedidos da rede, lado da escola.
import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, within, fireEvent, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import PedidosPage from "./PedidosPage.svelte";

const pedido = (id, situacao, extra = {}) => ({
  id, titulo: `Pedido ${id}`, motivo: `Motivo ${id}`, espera: "documento", espera_rotulo: "Pede um documento",
  prazo: "2026-12-28", prazo_original: null, dias: 7, situacao, resposta: null, respondido_em: null, documento: null, ...extra,
});
const DADOS = {
  confirmada: 1, hoje: "2026-12-21", resumo: { pendentes: 1, atrasados: 1 },
  pedidos: [
    pedido(1, "atrasado", { prazo: "2026-12-18", dias: -3 }),
    pedido(2, "pendente", { espera: "confirmacao", espera_rotulo: "Pede uma confirmação" }),
    pedido(3, "respondido", { resposta: "Feito.", respondido_em: "2026-12-10" }),
  ],
};

describe("PedidosPage (#1031)", () => {
  let enviado;
  beforeEach(() => {
    enviado = null;
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })),
      http.get("/api/gestor/:inep/pedidos", () => HttpResponse.json(DADOS)),
      http.get("/api/gestor/:inep/documentos", () => HttpResponse.json({ pastas: [], documentos: [{ id: 9, nome: "Ata.pdf" }], tags: [] })),
      http.post("/api/gestor/:inep/pedidos/:id/responder", async ({ request, params }) => {
        enviado = { id: params.id, ...(await request.json()) };
        return HttpResponse.json({ ok: 1 });
      }),
    );
  });

  it("abre pelo que a rede pediu, com o motivo e o prazo", async () => {
    render(PedidosPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("A rede pediu 2 coisas à escola:");
    expect(screen.getAllByTestId("resposta-item")[0]).toHaveTextContent("Pedido 1: venceu em 18/12");
    const abertos = within(screen.getByTestId("pedidos-abertos")).getAllByTestId("pedido");
    expect(abertos).toHaveLength(2);
    expect(abertos[0]).toHaveTextContent("Por quê: Motivo 1");
    expect(abertos[0]).toHaveTextContent("Atrasado");
    expect(abertos[0]).toHaveTextContent("Pede um documento; prazo 18/12/2026 (venceu em 18/12).");
    expect(screen.getByTestId("secao-pedidos-respondidos-resumo")).toHaveTextContent("1 pedido respondido.");
  });

  it("o documento é obrigatório quando a rede pede um; com ele, a resposta vai", async () => {
    render(PedidosPage);
    const [p1] = within(await screen.findByTestId("pedidos-abertos")).getAllByTestId("pedido");
    await fireEvent.click(within(p1).getByTestId("pedido-abrir"));
    await fireEvent.input(within(p1).getByTestId("pedido-resposta"), { target: { value: "Segue a ata." } });
    await fireEvent.click(within(p1).getByTestId("pedido-enviar"));
    expect(await within(p1).findByRole("alert")).toHaveTextContent("A rede pediu um documento");
    await fireEvent.change(within(p1).getByTestId("pedido-documento"), { target: { value: "9" } });
    await fireEvent.click(within(p1).getByTestId("pedido-enviar"));
    await waitFor(() => expect(enviado).toEqual({ id: "1", resposta: "Segue a ata.", documento_id: 9 }));
  });

  it("a conta não confirmada vê só quantos há e o recado", async () => {
    server.use(http.get("/api/gestor/:inep/pedidos", () => HttpResponse.json({ confirmada: 0, abertos: 2, pedidos: [] })));
    render(PedidosPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("A rede tem 2 pedidos abertos para a escola.");
    expect(screen.getByTestId("resposta-item")).toHaveTextContent("confirmar esta conta");
    expect(screen.queryByTestId("pedido")).toBeNull();
  });
});
