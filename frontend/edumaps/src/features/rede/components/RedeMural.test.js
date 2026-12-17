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
