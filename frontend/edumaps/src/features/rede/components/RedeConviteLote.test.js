import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { resetRedeMock } from "../mocks/redeHandlers.js";
import RedeConviteLote from "./RedeConviteLote.svelte";
import RedeContasEscolas from "./RedeContasEscolas.svelte";

// #1042 (OE-01): convidar várias escolas de uma vez, por e-mail da plataforma.
describe("RedeConviteLote (#1042)", () => {
  beforeEach(() => {
    resetRedeMock();
    setApiToken(REDE_TOKEN);
  });

  const LISTA = "INEP;Nome;E-mail\n11000040;Maria Três;maria@exemplo.test\n11000023;Outra;outra@exemplo.test\n99999999;Fora;fora@exemplo.test";

  async function colarEConferir() {
    await fireEvent.click(screen.getByRole("button", { name: /Convidar várias escolas/ }));
    await fireEvent.input(screen.getByLabelText(/As escolas/), { target: { value: LISTA } });
    await fireEvent.click(screen.getByRole("button", { name: "Conferir a lista" }));
    return screen.findByTestId("convite-lote-resumo");
  }

  it("a prévia diz, por linha, o que convida e por que fica de fora", async () => {
    render(RedeConviteLote);
    const resumo = await colarEConferir();
    expect(resumo).toHaveTextContent("1 de 3 linhas serão convidadas; 2 ficam de fora");
    expect(resumo).toHaveTextContent("parecia um cabeçalho");
    const linhas = screen.getAllByTestId("convite-lote-linha");
    expect(linhas[0]).toHaveTextContent("Convida");
    expect(linhas[1]).toHaveTextContent("já tem uma conta confirmada");
    expect(linhas[2]).toHaveTextContent("não é das redes da sua conta");
    expect(screen.getByRole("button", { name: "Convidar 1 escola" })).toBeEnabled();
  });

  it("convidar: o resultado e a lista recarregada", async () => {
    let recarregou = 0;
    render(RedeConviteLote, { props: { onconvidou: () => recarregou++ } });
    await colarEConferir();
    await fireEvent.click(screen.getByRole("button", { name: "Convidar 1 escola" }));
    expect(await screen.findByText(/1 escola convidada: os e-mails estão na fila/)).toBeInTheDocument();
    expect(screen.getAllByTestId("convite-lote-linha")[0]).toHaveTextContent("Convidada: e-mail na fila");
    expect(recarregou).toBe(1);
    expect(screen.getByLabelText(/As escolas/)).toHaveValue("");
  });

  it("sem o e-mail da plataforma: avisa e não deixa convidar", async () => {
    server.use(http.post("/api/rede/escolas/convites/previa", () => HttpResponse.json({
      linhas: [{ linha: 1, cod_inep: "11000040", nome: "Maria", email: "m@x.test", escola: "EMEF Rede Três", situacao: "convidar" }],
      cabecalho_ignorado: false, email_pronto: false, totais: { linhas: 1, convidar: 1, fora: 0 } })));
    render(RedeConviteLote);
    await colarEConferir();
    expect(screen.getByTestId("convite-lote-sem-email")).toHaveTextContent("não está configurado");
    expect(screen.getByRole("button", { name: "Convidar 1 escola" })).toBeDisabled();
  });

  it("o erro da API em palavras", async () => {
    server.use(http.post("/api/rede/escolas/convites/previa", () => HttpResponse.json({ error: "No máximo 500 linhas por vez." }, { status: 400 })));
    render(RedeConviteLote);
    await fireEvent.click(screen.getByRole("button", { name: /Convidar várias escolas/ }));
    await fireEvent.input(screen.getByLabelText(/As escolas/), { target: { value: "x" } });
    await fireEvent.click(screen.getByRole("button", { name: "Conferir a lista" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("No máximo 500 linhas por vez.");
  });

  it("na lista: a situação do e-mail e o reenviar", async () => {
    render(RedeContasEscolas);
    await screen.findByTestId("contas-totais");
    await colarEConferir();
    await fireEvent.click(screen.getByRole("button", { name: "Convidar 1 escola" }));
    const tabela = screen.getByRole("table", { name: "Contas das escolas da rede" });
    const linha = (await within(tabela).findByText("Maria Três")).closest("li");
    await fireEvent.click(within(linha).getByRole("button", { name: "Reenviar por e-mail" }));
    expect(await within(linha).findByText("E-mail do convite na fila.")).toBeInTheDocument();
  });
});
