import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import * as api from "../api/redeApi.js";
import RedeDiretrizes from "./RedeDiretrizes.svelte";

describe("RedeDiretrizes (#842)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("a tabela por escola e programa, só com alerta por padrão, e o detalhe com o link do plano", async () => {
    render(RedeDiretrizes);
    const t = await screen.findByRole("table", { name: "Normas do PDDE nas ações das escolas da rede" });
    const linhas = () => within(t).getAllByRole("rowheader").map((r) => `${r.textContent.trim()}|${r.nextElementSibling.textContent.trim()}`);
    expect(linhas()).toEqual(["EMEF Rede Um|PDDE Básico", "EMEF Rede Um|PDDE Qualidade"]);
    expect(screen.getByText(/Prazo da prestação de contas definido pela rede/)).toHaveTextContent(/31\/03\/\d{4}/);
    expect(screen.getByText(/Não é parecer: a decisão e o motivo são da escola/)).toBeInTheDocument();

    await fireEvent.click(screen.getByLabelText("Só ações com alerta"));
    expect(linhas()).toHaveLength(4);

    await fireEvent.change(screen.getByLabelText("Programa"), { target: { value: "PDDE Qualidade" } });
    expect(linhas()).toEqual(["EMEF Rede Um|PDDE Qualidade"]);

    await fireEvent.change(screen.getByLabelText("Programa"), { target: { value: "PDDE Básico" } });
    const um = within(t).getAllByRole("rowheader").find((r) => r.textContent.includes("Rede Um")).closest("tr");
    await fireEvent.click(within(um).getByRole("button", { name: "Ver ações" }));
    const lista = screen.getByRole("list", { name: "Ações sinalizadas de EMEF Rede Um" });
    expect(lista).toHaveTextContent("vedação apontada, seguiu apesar: “Verba própria”");
    expect(lista).toHaveTextContent("Resolução CD/FNDE nº 15/2021, Art. 4º, § 2º, II");
    expect(lista).toHaveTextContent("sem base encontrada (sem norma vigente para a destinação)");
    expect(within(lista).getAllByRole("link", { name: "Ver no plano: Plano 2026" })[0]).toHaveAttribute("href", "/rede/escolas/11000023/planos/5/relatorio");
  });

  it("o CSV do exercício mostrado", async () => {
    const spy = vi.spyOn(api, "baixarRedeDiretrizesCsv").mockResolvedValue();
    render(RedeDiretrizes);
    await screen.findByRole("table", { name: "Normas do PDDE nas ações das escolas da rede" });
    await fireEvent.click(screen.getByRole("button", { name: "Baixar CSV" }));
    expect(spy).toHaveBeenCalledWith(new Date().getFullYear());
  });
});
