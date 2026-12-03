import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeManutencao from "./RedeManutencao.svelte";

describe("RedeManutencao", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("a tabela na ordem do servidor e ordenável por coluna, sem nota", async () => {
    render(RedeManutencao);
    const t = await screen.findByRole("table", { name: "Manutenção das escolas da rede" });
    const nomes = () => within(t).getAllByRole("rowheader").map((r) => r.textContent.trim());
    expect(nomes()).toEqual(["EMEF Rede Um", "EMEF Rede Dois"]);
    await fireEvent.click(within(t).getByRole("button", { name: "PDDE por aluno" }));
    expect(nomes()).toEqual(["EMEF Rede Dois", "EMEF Rede Um"]);
    expect(within(t).queryByText(/nota/i)).not.toBeInTheDocument();
    expect(t).toHaveTextContent("—");
    // #761: sem ação PDDE no plano, o saldo é "não acompanhado"
    const dois = within(t).getByText("EMEF Rede Dois").closest("tr");
    expect(within(dois).getByText("não acompanhado")).toBeInTheDocument();
  });
});
