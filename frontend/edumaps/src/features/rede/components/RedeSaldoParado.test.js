import { describe, it, expect, beforeEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeSaldoParado from "./RedeSaldoParado.svelte";

describe("RedeSaldoParado", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("lista as escolas com o saldo parado", async () => {
    render(RedeSaldoParado);
    expect(await screen.findByRole("table", { name: "Escolas com saldo do PDDE parado" })).toBeInTheDocument();
    expect(screen.getByText("EMEF Rede Um")).toBeInTheDocument();
    expect(screen.getByText(/1 de 3 escolas da rede/)).toBeInTheDocument();
    expect(screen.getByText("09/2024")).toBeInTheDocument();
  });
});
