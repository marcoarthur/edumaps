import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import UexEscolaCard from "./UexEscolaCard.svelte";

const INEP = "60714003";
const URL = `/api/gestor/${INEP}/pdde/uex`;

const base = {
  codigo_inep: Number(INEP),
  codigo_ibge: "9971401",
  ligacao: null,
  sem_uex: false,
  confirmado_em: null,
  sugestao: {
    cnpj_uex: "60714000000103",
    nome_uex: "CAIXA ESCOLAR SANTA RITA",
    confianca: "baixa",
    pontuacao: 1,
    margem: 0,
    total: 300,
  },
  auditoria: [],
  versao: "uex-escola-v1",
  tem_pdde: true,
};

function logar() {
  localStorage.setItem("edumaps_gestor_token", "tok");
}

describe("UexEscolaCard", () => {
  beforeEach(() => localStorage.clear());

  it("sem sessão o cartão não aparece", async () => {
    render(UexEscolaCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 20));
    expect(screen.queryByText("A UEx da sua escola")).not.toBeInTheDocument();
  });

  it("gestor de outra escola (403): o cartão não aparece", async () => {
    logar();
    server.use(http.get(URL, () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(UexEscolaCard, { inep: INEP });
    await new Promise((r) => setTimeout(r, 30));
    expect(screen.queryByText("A UEx da sua escola")).not.toBeInTheDocument();
  });

  it("sugestão baixa: mostra o selo e confirma", async () => {
    logar();
    let corpo = null;
    server.use(
      http.get(URL, () => HttpResponse.json(base)),
      http.put(URL, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({
          ...base,
          sugestao: null,
          ligacao: { ...base.sugestao, origem: "gestor", confianca: "confirmada", confirmado_em: "2026-12-02 10:00", desde: "202301", ate: "202301" },
          auditoria: [{ acao: "confirmou", cnpj_anterior: null, cnpj_novo: "60714000000103", em: "2026-12-02 10:00" }],
        });
      }),
    );
    render(UexEscolaCard, { inep: INEP });
    expect(await screen.findByText("A UEx da sua escola")).toBeInTheDocument();
    expect(screen.getByText("Nenhuma UEx está ligada a esta escola.")).toBeInTheDocument();
    expect(screen.getByText(/confiança baixa/)).toBeInTheDocument();
    expect(screen.getByText(/60\.714\.000\/0001-03/)).toBeInTheDocument();

    await fireEvent.click(screen.getByRole("button", { name: "Confirmar a sugestão" }));
    await waitFor(() => expect(corpo).toEqual({ cnpj_uex: "60714000000103" }));
    const selo = await screen.findByText(/confirmada por você/);
    expect(selo.textContent.replace(/\s+/g, " ")).toMatch(/confirmada por você em 2026-12-02 10:00/);
    expect(screen.getByText(/Recebeu R\$\s*300,00 do PDDE de 01\/2023 a 01\/2023/)).toBeInTheDocument();
    expect(screen.getByText(/Confirmou a UEx/)).toBeInTheDocument();
  });

  it("não é esta: busca no município e escolhe outra", async () => {
    logar();
    let corpo = null;
    server.use(
      http.get(URL, () =>
        HttpResponse.json({
          ...base,
          sugestao: null,
          ligacao: { cnpj_uex: "60714000000101", nome_uex: "APM DA EMEF PROF JOSE DA SILVA", origem: "automatica", confianca: "alta", total: 900, desde: "202301", ate: "202302" },
        }),
      ),
      http.get(`${URL}/alternativas`, () =>
        HttpResponse.json({ uex: [{ cnpj_uex: "60714000000103", nome_uex: "CAIXA ESCOLAR SANTA RITA", total: 300, sugerida_para: 60714004 }] }),
      ),
      http.put(URL, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ ...base, sugestao: null, ligacao: null, sem_uex: false });
      }),
    );
    render(UexEscolaCard, { inep: INEP });
    expect(await screen.findByText(/confiança alta/)).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Confirmar esta UEx" })).toBeInTheDocument();

    await fireEvent.click(screen.getByRole("button", { name: "Não é esta" }));
    expect(await screen.findByText("CAIXA ESCOLAR SANTA RITA")).toBeInTheDocument();
    expect(screen.getByText(/ligada pelo nome a outra escola/)).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "É esta" }));
    await waitFor(() => expect(corpo).toEqual({ cnpj_uex: "60714000000103" }));
  });

  it("sem UEx: grava e mostra", async () => {
    logar();
    let corpo = null;
    server.use(
      http.get(URL, () => HttpResponse.json(base)),
      http.put(URL, async ({ request }) => {
        corpo = await request.json();
        return HttpResponse.json({ ...base, sugestao: null, sem_uex: true, confirmado_em: "2026-12-02 11:00" });
      }),
    );
    render(UexEscolaCard, { inep: INEP });
    await fireEvent.click(await screen.findByRole("button", { name: "Minha escola não tem UEx" }));
    await waitFor(() => expect(corpo).toEqual({ sem_uex: true }));
    expect(await screen.findByText("não tem UEx")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Minha escola não tem UEx" })).not.toBeInTheDocument();
  });

  it("ligação pelo FNDE: o selo e a busca dizem quando a UEx é de outra escola pelo FNDE", async () => {
    logar();
    server.use(
      http.get(URL, () =>
        HttpResponse.json({
          ...base,
          sugestao: null,
          ligacao: { cnpj_uex: "60714000000101", nome_uex: "APM DA EMEF", origem: "fnde", confianca: "fnde", total: 900, desde: "202301", ate: "202302" },
        }),
      ),
      http.get(`${URL}/alternativas`, () =>
        HttpResponse.json({ uex: [{ cnpj_uex: "60714000000103", nome_uex: "CAIXA ESCOLAR SANTA RITA", total: 300, sugerida_para: null, fnde_para: 60714004 }] }),
      ),
    );
    render(UexEscolaCard, { inep: INEP });
    expect(await screen.findByText(/ligação pelo FNDE \(PDDE Info\)/)).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Não é esta" }));
    expect(await screen.findByText(/ligada pelo FNDE a outra escola/)).toBeInTheDocument();
  });

  it("município sem PDDE carregado", async () => {
    logar();
    server.use(http.get(URL, () => HttpResponse.json({ ...base, sugestao: null, tem_pdde: false })));
    render(UexEscolaCard, { inep: INEP });
    expect(await screen.findByText(/Ainda não há repasses do PDDE carregados/)).toBeInTheDocument();
  });

  it("erro do servidor ao salvar aparece no cartão", async () => {
    logar();
    server.use(
      http.get(URL, () => HttpResponse.json(base)),
      http.put(URL, () => HttpResponse.json({ error: "Esta UEx não recebeu PDDE no município da escola." }, { status: 422 })),
    );
    render(UexEscolaCard, { inep: INEP });
    await fireEvent.click(await screen.findByRole("button", { name: "Confirmar a sugestão" }));
    expect(await screen.findByRole("alert")).toHaveTextContent(/não recebeu PDDE/);
  });
});
