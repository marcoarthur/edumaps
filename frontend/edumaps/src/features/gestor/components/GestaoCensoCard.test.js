// #992 (rodada PD): a gestão da escola no Censo, ao lado da rede.
import { describe, it, expect } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import GestaoCensoCard from "./GestaoCensoCard.svelte";
import { GESTAO_CENSO } from "../mocks/gestaoCensoHandlers.js";

describe("GestaoCensoCard (#992)", () => {
  it("mostra o que o Censo registrou, ao lado da rede e da UF, sem nota", async () => {
    render(GestaoCensoCard, { props: { inep: 52091627 } });
    const card = await screen.findByTestId("gestao-censo");
    expect(within(card).getByRole("heading", { level: 2 })).toHaveTextContent("A gestão da escola no Censo 2025");
    expect(within(card).getByTestId("gestao-censo-aviso")).toHaveTextContent(/quem dirigia a escola antes/);
    const itens = within(card).getByTestId("gestao-censo-itens");
    expect(itens).toHaveTextContent("rede municipal de Vila Esperança");
    const linha = within(itens).getAllByTestId("gestao-censo-linha")[0];
    expect(linha).toHaveTextContent(/gestão escolar \(80 h ou mais\)\s*0 de 1\s*31,3%\s*27%/);
    expect(within(card).getByTestId("gestao-censo-acesso")).toHaveTextContent("Indicação ou escolha da gestão");
    expect(card).toHaveTextContent("Nenhuma é melhor que outra");
    expect(card).not.toHaveTextContent(/você não tem|abaixo d|acima d|precisa/i);
    expect(card).toHaveTextContent("a secretaria vê só o número da rede");
    expect(within(card).getByTestId("gestao-censo-trilha")).toHaveTextContent("Onde fazer a formação em gestão: 3 ofertas");
  });

  it("sem oferta para a escola, o cartão não aponta uma página vazia (#999, GM-04)", async () => {
    server.use(http.get("/api/gestor/:inep/gestao-censo", () => HttpResponse.json({ ...GESTAO_CENSO, formacoes: 0 })));
    render(GestaoCensoCard, { props: { inep: 52091627 } });
    const card = await screen.findByTestId("gestao-censo");
    expect(within(card).queryByTestId("gestao-censo-trilha")).toBeNull();
  });

  it("a escola sem registro de gestor no Censo", async () => {
    server.use(http.get("/api/gestor/:inep/gestao-censo", () =>
      HttpResponse.json({ ano: 2025, sem_registro: 1, aviso: "O Censo Escolar 2025 não registrou gestores para a escola." })));
    render(GestaoCensoCard, { props: { inep: 52091627 } });
    expect(await screen.findByTestId("gestao-censo-sem-registro")).toHaveTextContent("não registrou gestores");
  });

  it("a rede pequena: o número não aparece", async () => {
    server.use(http.get("/api/gestor/:inep/gestao-censo", () =>
      HttpResponse.json({ ...GESTAO_CENSO, rede: { suprimido: 1, nome: "rede estadual de Vila Esperança" },
        itens: GESTAO_CENSO.itens.map((l) => ({ ...l, rede: null })) })));
    render(GestaoCensoCard, { props: { inep: 52091627 } });
    const card = await screen.findByTestId("gestao-censo");
    expect(card).toHaveTextContent("menos de 5 gestores: o número não aparece");
    expect(within(card).getAllByTestId("gestao-censo-linha")[0]).toHaveTextContent("—");
  });

  it("não aparece para quem não é o gestor da escola", async () => {
    server.use(http.get("/api/gestor/:inep/gestao-censo", () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(GestaoCensoCard, { props: { inep: 52091627 } });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("gestao-censo")).toBeNull();
  });
});
