// #1033 (rodada OP, OP-07): o registro da autoavaliação de um ano.
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, within, fireEvent, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import AutoavaliacaoEditarPage from "./AutoavaliacaoEditarPage.svelte";
import { CATALOGO } from "@/features/autoavaliacao/mocks/handlers.js";

const REG = {
  ano: 2026, existe: 1, situacao: "rascunho", realizada_em: "2026-03-10", coordenacao: "Conselho Escolar", observacao: null,
  participantes: { professores: 12 }, catalogo: CATALOGO,
  cores: [{ dimensao: 1, indicador: 1, cor: "vermelho", divergencia: 0, justificativa: "Brigas no recreio.", encaminhar: 0, problema: null }],
  prioridades: [
    { id: 5, dimensao: 1, indicador: 1, problema: "Brigas no recreio", ordem: 1,
      no_plano: { objetivo_id: 9, plano_id: 3, plano_titulo: "Plano de ação da autoavaliação 2026", levada_em: "2026-03-12" } },
    { id: 6, dimensao: 7, indicador: null, problema: "Banheiros insuficientes", ordem: 2, no_plano: null },
  ],
};

describe("AutoavaliacaoEditarPage (#1033)", () => {
  let salvo, levado;
  const antes = window.location.href;
  beforeEach(() => {
    salvo = levado = null;
    window.history.replaceState({}, "", "/gestor/autoavaliacao/2026/editar");
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })),
      http.get("/api/gestor/:inep/autoavaliacao/:ano", () => HttpResponse.json(REG)),
      http.get("/api/gestor/:inep/planos", () => HttpResponse.json({ planos: [
        { id: 3, titulo: "Plano de ação da autoavaliação 2026", situacao: "rascunho" }, { id: 4, titulo: "PPP", situacao: "encerrado" }] })),
      http.put("/api/gestor/:inep/autoavaliacao/:ano", async ({ request }) => { salvo = await request.json(); return HttpResponse.json(REG); }),
      http.post("/api/gestor/:inep/autoavaliacao/:ano/levar-ao-plano", async ({ request }) => {
        levado = await request.json(); return HttpResponse.json({ plano_id: 3, levadas: 1 });
      }),
    );
  });
  afterEach(() => window.history.replaceState({}, "", antes));

  it("as dimensões abrem recolhidas, com o resumo; a cor vem com a forma", async () => {
    render(AutoavaliacaoEditarPage);
    expect(await screen.findByTestId("secao-aa-dim-1-resumo")).toHaveTextContent("1 de 2 indicadores com cor; a dimensão: sem cor.");
    await fireEvent.click(screen.getByRole("button", { name: /1\. Ambiente educativo/ }));
    expect(screen.getByTestId("cor-1-1-vermelho")).toBeChecked();
    expect(screen.getByTestId("just-1-1")).toHaveValue("Brigas no recreio.");
  });

  it("grava a cor, o encaminhado e as prioridades na ordem", async () => {
    render(AutoavaliacaoEditarPage);
    await screen.findByTestId("secao-aa-dim-1-resumo");
    await fireEvent.click(screen.getByRole("button", { name: /1\. Ambiente educativo/ }));
    await fireEvent.click(screen.getByTestId("cor-1-2-amarelo"));
    await fireEvent.click(screen.getByTestId("enc-1-2"));
    await fireEvent.input(screen.getByTestId("prob-1-2"), { target: { value: "A escola não tem festas." } });
    await fireEvent.click(screen.getByTestId("aa-prioridade-nova"));
    const novas = screen.getAllByTestId("aa-prioridade-problema");
    await fireEvent.input(novas.at(-1), { target: { value: "Festas com as famílias" } });
    await fireEvent.click(screen.getByTestId("aa-salvar"));
    await waitFor(() => expect(salvo).not.toBeNull());
    expect(salvo.coordenacao).toBe("Conselho Escolar");
    expect(salvo.cores.find((c) => c.dimensao === 1 && c.indicador === 2)).toEqual({
      dimensao: 1, indicador: 2, cor: "amarelo", divergencia: 0, justificativa: "", encaminhar: 1, problema: "A escola não tem festas." });
    expect(salvo.prioridades).toEqual([
      { id: 5, dimensao: 1, indicador: 1, problema: "Brigas no recreio" },
      { id: 6, dimensao: 7, indicador: null, problema: "Banheiros insuficientes" },
      { id: null, dimensao: 1, indicador: null, problema: "Festas com as famílias" },
    ]);
    expect(await screen.findByTestId("aa-mensagem")).toHaveTextContent("Registro salvo.");
  });

  it("a prioridade levada mostra o plano; as outras vão a um plano escolhido (nunca o encerrado)", async () => {
    render(AutoavaliacaoEditarPage);
    expect(await screen.findByTestId("aa-prioridade-no-plano")).toHaveTextContent("No plano: Plano de ação da autoavaliação 2026.");
    const levar = screen.getByTestId("aa-levar");
    expect(levar).toHaveTextContent("1 prioridade ainda não foi ao plano de gestão.");
    const opcoes = within(screen.getByTestId("aa-levar-destino")).getAllByRole("option").map((o) => o.textContent);
    expect(opcoes).toEqual(['Um plano de ação novo ("Plano de ação da autoavaliação 2026")', "Plano de ação da autoavaliação 2026 (rascunho)"]);
    await fireEvent.change(screen.getByTestId("aa-levar-destino"), { target: { value: "3" } });
    await fireEvent.click(screen.getByTestId("aa-levar-botao"));
    await waitFor(() => expect(levado).toEqual({ plano_id: 3 }));
    expect(await screen.findByTestId("aa-mensagem")).toHaveTextContent("1 prioridade foi para o plano.");
  });

  it("concluída é só leitura, com o reabrir", async () => {
    server.use(http.get("/api/gestor/:inep/autoavaliacao/:ano", () => HttpResponse.json({ ...REG, situacao: "concluida", concluida_em: "2026-03-15" })));
    render(AutoavaliacaoEditarPage);
    expect(await screen.findByTestId("autoavaliacao-concluida")).toHaveTextContent("Concluída em 15/03/2026");
    expect(screen.queryByTestId("aa-salvar")).toBeNull();
    expect(screen.getByTestId("aa-data")).toBeDisabled();
  });
});
