import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { resetRedeMock } from "../mocks/redeHandlers.js";
import RedeContasEscolas from "./RedeContasEscolas.svelte";

// #897 (PL-01), #898 (PL-02): quais escolas entraram; confirmar, recusar, convidar.
describe("RedeContasEscolas (#897, #898)", () => {
  beforeEach(() => {
    resetRedeMock();
    setApiToken(REDE_TOKEN);
  });

  const linhaDe = (nome) => within(screen.getByRole("table", { name: "Contas das escolas da rede" })).getByText(nome).closest("tr");

  it("os totais e a situação de cada escola", async () => {
    render(RedeContasEscolas);
    const tot = await screen.findByTestId("contas-totais");
    expect(tot).toHaveTextContent("Confirmadas 1");
    expect(tot).toHaveTextContent("A confirmar 1");
    expect(tot).toHaveTextContent("Sem conta 1");
    expect(tot).toHaveTextContent("Entraram nos últimos 7 dias 1");
    expect(linhaDe("EMEF Rede Um")).toHaveTextContent("confirmada pela rede");
    const dois = linhaDe("EMEF Rede Dois");
    expect(dois).toHaveTextContent("a confirmar");
    expect(dois).toHaveTextContent("fulana@exemplo.test");
    expect(linhaDe("EMEF Rede Três")).toHaveTextContent("Nenhuma conta.");
  });

  it("confirmar a conta a confirmar", async () => {
    let corpo = null;
    server.use(http.put("/api/rede/contas-escolas/:id", async ({ request, params }) => {
      corpo = { id: params.id, ...(await request.json()) };
      return HttpResponse.json({ id: Number(params.id), situacao: corpo.situacao });
    }));
    render(RedeContasEscolas);
    await screen.findByTestId("contas-totais");
    await fireEvent.click(within(linhaDe("EMEF Rede Dois")).getByRole("button", { name: "Confirmar" }));
    await waitFor(() => expect(corpo).toEqual({ id: "902", situacao: "confirmada" }));
  });

  it("filtrar as escolas sem conta", async () => {
    render(RedeContasEscolas);
    await screen.findByTestId("contas-totais");
    await fireEvent.change(screen.getByLabelText("Mostrar"), { target: { value: "sem_conta" } });
    expect(screen.getByText("Mostrando 1 de 3 escola(s)")).toBeInTheDocument();
    expect(screen.queryByText("EMEF Rede Um")).not.toBeInTheDocument();
  });

  it("convidar a diretora: o link de uso único", async () => {
    render(RedeContasEscolas);
    await screen.findByTestId("contas-totais");
    await fireEvent.click(within(linhaDe("EMEF Rede Três")).getByRole("button", { name: "Convidar a diretora" }));
    const form = screen.getByRole("form", { name: "Convidar a diretora de EMEF Rede Três" });
    await fireEvent.input(within(form).getByLabelText("Nome"), { target: { value: "Diretora Três" } });
    await fireEvent.input(within(form).getByLabelText("E-mail"), { target: { value: "tres@exemplo.test" } });
    await fireEvent.submit(form);
    const link = await screen.findByTestId("contas-link");
    expect(within(link).getByLabelText("Link do convite").value).toMatch(/\/rede\/convite\/[A-Za-z0-9_-]{43}$/);
    await waitFor(() => expect(linhaDe("EMEF Rede Três")).toHaveTextContent("convidada (link ainda não usado)"));
  });
});
