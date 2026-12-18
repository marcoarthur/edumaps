import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within, waitFor } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { resetRedeMock } from "../mocks/redeHandlers.js";
import RedeMural from "./RedeMural.svelte";

// #961 (MP-05): a rede vê o Mural das escolas, suspende e liga o período eleitoral.
describe("RedeMural (#961)", () => {
  beforeEach(() => {
    resetRedeMock();
    setApiToken(REDE_TOKEN);
  });

  const linhaDe = (nome) => within(screen.getByRole("table", { name: "Mural das escolas da rede" })).getByText(nome).closest("tr");

  it("os totais, as escolas, o lembrete e o feed do território", async () => {
    render(RedeMural);
    expect(await screen.findByTestId("mural-totais")).toHaveTextContent("1 de 2 escolas com o Mural · 3 publicações");
    expect(screen.getByTestId("mural-lembrete")).toHaveTextContent("eleição municipal de 2028");
    expect(linhaDe("EMEF Rede Um")).toHaveTextContent("no ar");
    expect(screen.getByRole("link", { name: "EMEF Rede Um" })).toHaveAttribute("href", "/mural/11000023");
    expect(screen.getByTestId("mural-territorio")).toHaveTextContent("EMEF Rede Um · Reunião: Conselho de março");
  });

  it("suspende e retoma uma escola, com o motivo", async () => {
    render(RedeMural);
    await screen.findByTestId("mural-totais");
    await fireEvent.click(screen.getByRole("button", { name: "Suspender o Mural de EMEF Rede Um" }));
    const form = screen.getByTestId("mural-suspender-form");
    await fireEvent.click(within(form).getByRole("button", { name: "Suspender" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Escreva o motivo");
    await fireEvent.input(within(form).getByRole("textbox"), { target: { value: "Conteúdo em revisão pela secretaria." } });
    await fireEvent.click(within(form).getByRole("button", { name: "Suspender" }));
    await waitFor(() => expect(linhaDe("EMEF Rede Um")).toHaveTextContent("suspenso (esta escola): Conteúdo em revisão"));
    expect(screen.getByTestId("mural-totais")).toHaveTextContent("1 fora do ar");
    await fireEvent.click(within(linhaDe("EMEF Rede Um")).getByRole("button", { name: "Retomar" }));
    await waitFor(() => expect(linhaDe("EMEF Rede Um")).toHaveTextContent("no ar"));
  });

  it("liga o modo período eleitoral com as datas sugeridas e desliga", async () => {
    render(RedeMural);
    await screen.findByTestId("mural-totais");
    expect(screen.getByLabelText("De")).toHaveValue("2028-07-01");
    expect(screen.getByLabelText("até")).toHaveValue("2028-10-29");
    await fireEvent.click(screen.getByRole("button", { name: "Ligar o modo período eleitoral" }));
    expect(await screen.findByTestId("mural-periodo")).toHaveTextContent("Agendado: de 01/07/2028 a 29/10/2028");
    await fireEvent.click(screen.getByRole("button", { name: "Desligar" }));
    await waitFor(() => expect(screen.queryByTestId("mural-periodo")).toBeNull());
  });

  it("suspende a rede inteira", async () => {
    render(RedeMural);
    await screen.findByTestId("mural-totais");
    await fireEvent.click(screen.getByRole("button", { name: "Suspender o Mural da rede inteira" }));
    await fireEvent.input(within(screen.getByTestId("mural-suspender-form")).getByRole("textbox"), { target: { value: "Revisão geral do Mural da rede." } });
    await fireEvent.click(within(screen.getByTestId("mural-suspender-form")).getByRole("button", { name: "Suspender" }));
    expect(await screen.findByTestId("mural-rede-suspensa")).toHaveTextContent("Revisão geral do Mural da rede.");
    expect(linhaDe("EMEF Rede Dois")).toHaveTextContent("suspenso (a rede inteira)");
  });
});

// #980 (PZ-05, PZ-02, PZ-08): as redes sociais, as fotos e os pedidos de retirada.
describe("RedeMural: as fotos e as redes sociais (#980)", () => {
  beforeEach(() => {
    resetRedeMock();
    setApiToken(REDE_TOKEN);
  });

  it("mostra o pedido de retirada, retira pela secretaria com o motivo e repõe", async () => {
    render(RedeMural);
    expect(await screen.findByTestId("mural-pedidos-total")).toHaveTextContent("1 pedido(s) de retirada de foto");
    const foto = screen.getByTestId("mural-foto");
    expect(foto).toHaveTextContent("fora do ar (pedido de retirada)");
    expect(foto).toHaveTextContent('"Aparece uma criança na janela."');
    await fireEvent.click(within(foto).getByRole("button", { name: "Retirar pela secretaria" }));
    await fireEvent.click(within(foto).getByRole("button", { name: "Retirar a foto" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Escreva o motivo");
    await fireEvent.input(within(foto).getByRole("textbox"), { target: { value: "Foto da inauguração com o prefeito." } });
    await fireEvent.click(within(foto).getByRole("button", { name: "Retirar a foto" }));
    await waitFor(() => expect(screen.getByTestId("mural-foto")).toHaveTextContent("retirada pela secretaria"));
    await fireEvent.click(within(screen.getByTestId("mural-foto")).getByRole("button", { name: "Repor a foto" }));
    expect(await screen.findByTestId("mural-fila-vazia")).toBeInTheDocument();
    expect(screen.queryByTestId("mural-pedidos-total")).not.toBeInTheDocument();
  });

  it("a fila primeiro; as fotos de cada escola sob demanda (#985)", async () => {
    render(RedeMural);
    const fila = await screen.findByTestId("mural-fila");
    expect(within(fila).getAllByTestId("mural-foto")).toHaveLength(1);
    expect(fila).toHaveTextContent("EMEF Rede Um");
    const esc = screen.getByTestId("mural-fotos-escola");
    expect(esc).toHaveTextContent("EMEF Rede Um · 2 foto(s), 1 na fila");
    expect(screen.queryByText(/A horta da escola/)).toBeNull();
    await fireEvent.click(within(esc).getByRole("button", { name: "Ver as fotos desta escola" }));
    await waitFor(() => expect(within(esc).getAllByTestId("mural-foto")).toHaveLength(2));
    expect(esc).toHaveTextContent("A horta da escola com os canteiros novos.");
    // repor na fila atualiza também a escola aberta
    await fireEvent.click(within(fila).getByRole("button", { name: "Repor a foto" }));
    expect(await screen.findByTestId("mural-fila-vazia")).toBeInTheDocument();
    await waitFor(() => expect(within(esc).getAllByTestId("mural-foto")[0]).not.toHaveTextContent("fora do ar"));
    await fireEvent.click(within(esc).getByRole("button", { name: "Fechar" }));
    expect(within(esc).queryAllByTestId("mural-foto")).toHaveLength(0);
  });

  it("a rede desmarca uma rede social", async () => {
    render(RedeMural);
    const fs = await screen.findByTestId("mural-redes-sociais");
    const tiktok = within(fs).getByRole("checkbox", { name: "TikTok" });
    expect(tiktok).toBeChecked();
    await fireEvent.click(tiktok);
    await waitFor(() => expect(within(screen.getByTestId("mural-redes-sociais")).getByRole("checkbox", { name: "TikTok" })).not.toBeChecked());
  });

  it("a foto já revisada com pedido na fila: segue no ar e a rede mantém (#984)", async () => {
    resetRedeMock({ revisadaNaFila: true });
    render(RedeMural);
    const foto = await screen.findByTestId("mural-foto");
    expect(foto).toHaveTextContent("no ar (já revisada; pedido na fila)");
    await fireEvent.click(within(foto).getByRole("button", { name: "Manter a foto" }));
    expect(await screen.findByTestId("mural-fila-vazia")).toBeInTheDocument();
  });

  it("a rede desliga a galeria das escolas (#981)", async () => {
    render(RedeMural);
    const cb = within(await screen.findByTestId("mural-galeria-permitida")).getByRole("checkbox");
    expect(cb).toBeChecked();
    await fireEvent.click(cb);
    await waitFor(() => expect(within(screen.getByTestId("mural-galeria-permitida")).getByRole("checkbox")).not.toBeChecked());
  });
});
