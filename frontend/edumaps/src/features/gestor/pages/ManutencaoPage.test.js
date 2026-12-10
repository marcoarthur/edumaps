import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import ManutencaoPage from "./ManutencaoPage.svelte";
import { addToast } from "@/shared/stores/toastStore.js";

vi.mock("@/shared/stores/toastStore.js", () => ({ addToast: vi.fn() }));

const INEP = 60718001;
const BASE = `/api/gestor/${INEP}/manutencao`;
const lista = (over = {}) => ({
  codigo_inep: INEP, censo: 2025, versao: "manutencao-v1",
  totais: { abertas_essenciais: 2, abertas_desejaveis: 1, custo_informado: 12500, sem_custo: 2 },
  necessidades: [
    { id: 1, origem: "censo", chave: "agua_potavel", descricao: "Água potável", categoria: "essencial", custo_estimado: 12500, fonte_recurso: "pdde", situacao: "aberta" },
    { id: 2, origem: "inventario", chave: "item:9", descricao: "Reparar ou substituir: Bebedouro (ruim)", categoria: "essencial", custo_estimado: null, situacao: "aberta" },
    { id: 3, origem: "censo", chave: "quadra", descricao: "Quadra de esportes", categoria: "desejavel", custo_estimado: null, situacao: "no_plano", acao_id: 7, acao_plano_id: 5 },
    { id: 4, origem: "censo", chave: "rampas", descricao: "Rampas de acessibilidade", categoria: "essencial", situacao: "descartada", motivo_descarte: "Escola térrea" },
  ],
  ...over,
});

function logado(pedidos) {
  localStorage.setItem("edumaps_gestor_token", "tok");
  server.use(
    http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: INEP })),
    http.get(BASE, () => HttpResponse.json(lista())),
    http.get(`/api/gestor/${INEP}/planos`, () => HttpResponse.json({ planos: [{ id: 5, titulo: "Plano 2026", situacao: "vigente" }] })),
    http.put(`${BASE}/:id`, async ({ request, params }) => { pedidos.push(["PUT", params.id, await request.json()]); return HttpResponse.json({}); }),
    http.post(`${BASE}/:id/acao`, async ({ request, params }) => { pedidos.push(["ACAO", params.id, await request.json()]); return HttpResponse.json({}, { status: 201 }); }),
    http.post(BASE, async ({ request }) => { pedidos.push(["POST", null, await request.json()]); return HttpResponse.json({}, { status: 201 }); }),
  );
}

describe("ManutencaoPage", () => {
  beforeEach(() => { localStorage.clear(); vi.clearAllMocks(); });

  it("lista as necessidades com a origem, o custo e os totais (sem custo não é zero)", async () => {
    logado([]);
    render(ManutencaoPage);
    expect(await screen.findByText("Água potável")).toBeInTheDocument();
    expect(screen.getByText(/Essencial · pelo Censo 2025 · aberta/)).toBeInTheDocument();
    expect(screen.getByText(/pelo inventário · aberta\s*· sem custo informado/)).toBeInTheDocument();
    expect(screen.getByLabelText("Totais").textContent.replace(/\s+/g, " ")).toMatch(
      /Essenciais abertas\s*2\s*Desejáveis abertas\s*1\s*Custo informado\s*R\$\s*12\.500,00\s*Sem custo informado\s*2/);
    expect(screen.getByRole("link", { name: "Ver no plano" })).toHaveAttribute("href", "/gestor/planos/5");
    expect(screen.getByText(/Resolvidas e que não se aplicam \(1\)/)).toBeInTheDocument();
  });

  it("vira ação do plano, informa custo, descarta com motivo e cria a sua", async () => {
    const pedidos = [];
    logado(pedidos);
    render(ManutencaoPage);
    await screen.findByText("Água potável");
    const agua = screen.getByText("Água potável").closest("li");

    await fireEvent.click(within(agua).getByRole("button", { name: "Virar ação do plano" }));
    await fireEvent.click(within(agua).getByRole("button", { name: "Criar a ação" }));
    await waitFor(() => expect(pedidos).toContainEqual(["ACAO", "1", { plano_id: 5, prazo: null }]));

    const beb = screen.getByText(/Bebedouro/).closest("li");
    await fireEvent.click(within(beb).getByRole("button", { name: "Não se aplica" }));
    await fireEvent.click(within(beb).getByRole("button", { name: "Confirmar" }));
    expect(addToast).toHaveBeenCalledWith("Diga por que não se aplica.", "warning");
    await fireEvent.input(within(beb).getByLabelText("Por que não se aplica?"), { target: { value: "Já trocado" } });
    await fireEvent.click(within(beb).getByRole("button", { name: "Confirmar" }));
    await waitFor(() => expect(pedidos).toContainEqual(["PUT", "2", { descartar: true, motivo_descarte: "Já trocado" }]));

    const beb2 = screen.getByText(/Bebedouro/).closest("li");
    await fireEvent.click(within(beb2).getByRole("button", { name: "Custo e fonte" }));
    await fireEvent.input(within(beb2).getByLabelText("Custo estimado (R$)"), { target: { value: "900" } });
    await fireEvent.click(within(beb2).getByRole("button", { name: "Salvar" }));
    await waitFor(() => expect(pedidos).toContainEqual(["PUT", "2", { custo_estimado: "900", fonte_recurso: null, natureza: null }]));

    await fireEvent.click(screen.getByRole("button", { name: "Nova necessidade" }));
    await fireEvent.input(screen.getByLabelText("Descrição"), { target: { value: "Telhado da quadra" } });
    await fireEvent.click(screen.getAllByRole("button", { name: "Salvar" })[0]);
    await waitFor(() => expect(pedidos).toContainEqual(["POST", null, { descricao: "Telhado da quadra", categoria: "essencial", custo_estimado: null }]));
  });

  it("#840: na necessidade do PDDE, a natureza e o painel das normas; a decisão vai junto ao salvar", async () => {
    const pedidos = [];
    logado(pedidos);
    const DZ = `/api/gestor/${INEP}/diretrizes`;
    server.use(
      http.get(`/api/gestor/${INEP}/planos/evidencias/origens`, () => HttpResponse.json({ reunioes: [], documentos: [] })),
      http.get(`${DZ}/destinacoes`, () => HttpResponse.json({ exercicio: 2026, ano_pdde: 2025,
        destinacoes: [{ destinacao: "PDDE / PDDE Basico - 1 Parcela", propria: true, normas: [] }] })),
      http.post(`${DZ}/consultas`, () => HttpResponse.json({ id: 9, situacao: "pendente" }, { status: 202 })),
      http.get(`${DZ}/consultas/9`, () => HttpResponse.json({ id: 9, situacao: "pronta", estado: "ha_base", acao: "Água potável",
        versao: "diretrizes-v2", citados: [], justificativa: "" })),
      http.put(`${DZ}/consultas/9/decisao`, async ({ request }) => { pedidos.push(["DECISAO", await request.json()]); return HttpResponse.json({}); }),
    );
    render(ManutencaoPage);
    const agua = (await screen.findByText("Água potável")).closest("li");
    await fireEvent.click(within(agua).getByRole("button", { name: "Custo e fonte" }));
    await fireEvent.change(within(agua).getByLabelText("Natureza"), { target: { value: "capital" } });
    const painel = within(agua).getByTestId("painel-diretrizes");
    await fireEvent.click(await within(painel).findByRole("button", { name: "Consultar as normas" }));
    expect(await within(painel).findByText("Há base nas normas", {}, { timeout: 5000 })).toBeInTheDocument();
    await fireEvent.click(within(painel).getByLabelText(/confirmo a ação/));
    await fireEvent.click(within(agua).getByRole("button", { name: "Salvar" }));
    await waitFor(() => expect(pedidos).toContainEqual(["PUT", "1", { custo_estimado: 12500, fonte_recurso: "pdde", natureza: "capital" }]));
    await waitFor(() => expect(pedidos).toContainEqual(["DECISAO", { decisao: "confirmada", motivo: null, reuniao_id: null, necessidade_id: 1 }]));
  }, 10000);

  it("mostra a última consulta na linha da necessidade", async () => {
    logado([]);
    server.use(http.get(BASE, () => HttpResponse.json(lista({ necessidades: [
      { id: 1, origem: "gestor", descricao: "Pagar o vigia", categoria: "essencial", custo_estimado: null, fonte_recurso: "pdde",
        natureza: "custeio", situacao: "aberta", diretrizes: { estado: "ha_vedacao", decisao: "seguir_apesar", texto_mudou: true } },
    ] }))));
    render(ManutencaoPage);
    const linha = await screen.findByTestId("necessidade-diretriz");
    expect(linha).toHaveTextContent("Normas: A norma veda · segue apesar da vedação");
    expect(linha).toHaveTextContent("a descrição mudou");
  });

  it("sem sessão pede o login", async () => {
    server.use(http.get("/api/gestor/me", () => HttpResponse.json({ error: "x" }, { status: 401 })));
    render(ManutencaoPage);
    expect(await screen.findByText("Entre para ver o plano de manutenção da escola.")).toBeInTheDocument();
  });
});
