import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import AssessorCard from "./AssessorCard.svelte";

// #856 (épico #854): "O que merece atenção" no painel da escola.
const INEP = "60856001";
const URL = `/api/gestor/${INEP}/assessor`;

const aponte = (id, prazo, frase, extra = {}) => ({
  id,
  sinal: "pdde_sem_registro",
  chave: `k${id}`,
  versao: "assessor-v1",
  frase,
  dados: {},
  prazo,
  fonte: "PDDE Info (FNDE), 2025",
  link: "/gestor/dinheiro",
  sugestao: {
    acao: { descricao: `Sugestão ${id}`, fonte_recurso: "pdde" },
    necessidade: { descricao: `Necessidade ${id}` },
  },
  ...extra,
});

// a API devolve pelo prazo, com os sem prazo no fim
const APONTES = [
  aponte(1, "2026-12-20", "Primeiro pelo prazo"),
  aponte(2, "2026-12-31", "Segundo pelo prazo"),
  aponte(3, "2027-01-15", "Terceiro pelo prazo"),
  aponte(4, null, "Quarto, sem prazo", { sugestao: { acao: { descricao: "S4" }, necessidade: null } }),
];

function logar() {
  localStorage.setItem("edumaps_gestor_token", "tok");
}

function servir(apontes = APONTES) {
  server.use(http.get(URL, () => HttpResponse.json({ versao: "assessor-v1", perfil: {}, apontes })));
}

describe("AssessorCard", () => {
  beforeEach(() => localStorage.clear());

  it("sem sessão o cartão não aparece", async () => {
    render(AssessorCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.queryByText("O que merece atenção")).not.toBeInTheDocument();
  });

  it("gestor de outra escola (403): o cartão não aparece", async () => {
    logar();
    server.use(http.get(URL, () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(AssessorCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 30));
    expect(screen.queryByText("O que merece atenção")).not.toBeInTheDocument();
  });

  it("sem apontes: diz que não há nada a apontar", async () => {
    logar();
    servir([]);
    render(AssessorCard, { inep: INEP });
    expect(await screen.findByText(/Nada a apontar agora/)).toBeInTheDocument();
  });

  it("no máximo três, pelo prazo, e o resto em ver todos", async () => {
    logar();
    servir();
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    const itens = screen.getAllByTestId("aponte");
    expect(itens).toHaveLength(3);
    expect(itens.map((li) => li.querySelector("p").textContent)).toEqual([
      "Primeiro pelo prazo",
      "Segundo pelo prazo",
      "Terceiro pelo prazo",
    ]);
    expect(screen.queryByText("Quarto, sem prazo")).not.toBeInTheDocument();
    expect(within(itens[0]).getByText(/Prazo 20\/12\/2026/)).toBeInTheDocument();
    expect(within(itens[0]).getByText(/Fonte: PDDE Info \(FNDE\), 2025/)).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Ver todos (4)" }));
    expect(screen.getAllByTestId("aponte")).toHaveLength(4);
    expect(screen.getByText("Quarto, sem prazo")).toBeInTheDocument();
  });

  it("virar ação: o plano, a descrição sugerida e a fonte; o aponte sai", async () => {
    logar();
    servir();
    let corpo = null;
    server.use(
      http.get(`/api/gestor/${INEP}/planos`, () =>
        HttpResponse.json({ planos: [{ id: 77, titulo: "Plano 2026", situacao: "vigente" }] }),
      ),
      http.post(`${URL}/apontes/1/acao`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 1, desfecho: "virou_acao", acao: { id: 9 } }, { status: 201 });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Virar ação" })[0]);
    const desc = await screen.findByDisplayValue("Sugestão 1");
    await fireEvent.input(desc, { target: { value: "Comprar material com o saldo" } });
    await fireEvent.click(screen.getByRole("button", { name: "Criar a ação" }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo).toMatchObject({ plano_id: 77, descricao: "Comprar material com o saldo", fonte_recurso: "pdde" });
    await waitFor(() => expect(screen.queryByText("Primeiro pelo prazo")).not.toBeInTheDocument());
    // o quarto sobe para os três primeiros
    expect(screen.getByText("Quarto, sem prazo")).toBeInTheDocument();
  });

  it("virar necessidade: a descrição e a categoria; sem a opção quando o aponte já é de manutenção", async () => {
    logar();
    servir([APONTES[0], APONTES[3]]);
    let corpo = null;
    server.use(
      http.post(`${URL}/apontes/1/necessidade`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 1, desfecho: "virou_necessidade" }, { status: 201 });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    expect(screen.getAllByRole("button", { name: "Virar necessidade" })).toHaveLength(1);
    await fireEvent.click(screen.getByRole("button", { name: "Virar necessidade" }));
    await screen.findByDisplayValue("Necessidade 1");
    await fireEvent.click(screen.getByRole("button", { name: "Criar a necessidade" }));
    await waitFor(() => expect(corpo).toEqual({ descricao: "Necessidade 1", categoria: "essencial" }));
    await waitFor(() => expect(screen.queryByText("Primeiro pelo prazo")).not.toBeInTheDocument());
  });

  it("dispensar exige o motivo e tira o aponte", async () => {
    logar();
    servir();
    let corpo = null;
    server.use(
      http.put(`${URL}/apontes/2/desfecho`, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ id: 2, desfecho: "dispensado" });
      }),
    );
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Segundo pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Dispensar" })[1]);
    const conf = await screen.findByRole("button", { name: "Confirmar" });
    expect(conf).toBeDisabled();
    await fireEvent.input(screen.getByLabelText("Por que dispensar?"), { target: { value: "Já resolvido com a APM" } });
    await fireEvent.click(conf);
    await waitFor(() => expect(corpo).toEqual({ motivo: "Já resolvido com a APM" }));
    await waitFor(() => expect(screen.queryByText("Segundo pelo prazo")).not.toBeInTheDocument());
  });

  it("erro da API aparece no cartão", async () => {
    logar();
    servir();
    server.use(http.put(`${URL}/apontes/1/desfecho`, () => HttpResponse.json({ error: "Este aponte já tem desfecho." }, { status: 409 })));
    render(AssessorCard, { inep: INEP });
    await screen.findByText("Primeiro pelo prazo");
    await fireEvent.click(screen.getAllByRole("button", { name: "Dispensar" })[0]);
    await fireEvent.input(screen.getByLabelText("Por que dispensar?"), { target: { value: "x" } });
    await fireEvent.click(screen.getByRole("button", { name: "Confirmar" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Este aponte já tem desfecho.");
  });
});
