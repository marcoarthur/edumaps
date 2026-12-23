// src/features/rede/pages/RedeWhatsappPage.test.js — o WhatsApp da rede (#1032, fase 2).
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import RedeWhatsappPage from "./RedeWhatsappPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";

const MODELOS_VAZIOS = [
  { tipo: "reuniao", rotulo: "Convocação de reunião", nome: null, usavel: false },
  { tipo: "pesquisa", rotulo: "Aviso de pesquisa", nome: null, usavel: false },
  { tipo: "prazo", rotulo: "Lembrete de prazo", nome: null, usavel: false },
];
const MES = new Date().toISOString().slice(0, 7);
const CONTA = {
  tp_dependencia: 3, co_municipio: 1100015, configurada: true, ligado: true, token_definido: true,
  waba_id: "9876543210", phone_number_id: "1234567", numero_exibicao: "+55 61 99999-0000",
  webhook_caminho: "/api/canais/whatsapp/webhook/abc", verify_token: "abc", verificado_em: "2026-12-21T10:00:00Z",
  suspenso: false,
  modelos: [
    { tipo: "reuniao", rotulo: "Convocação de reunião", nome: "convite_reuniao", idioma: "pt_BR", situacao: "APPROVED",
      categoria: "UTILITY", parametros: 4, corpo: "A escola {{1}} convida: {{2}}, {{3}}. Sair: {{4}}", usavel: true },
    { tipo: "pesquisa", rotulo: "Aviso de pesquisa", nome: "aviso_pesquisa", idioma: "pt_BR", situacao: "PENDING",
      categoria: "MARKETING", parametros: 3, usavel: false },
    { tipo: "prazo", rotulo: "Lembrete de prazo", nome: null, usavel: false },
  ],
  gasto: { precos: { utility: 0.05 }, meses: [
    { mes: MES, cobradas: 3, estimativa: 0.15, sem_preco: 0, escolas: [
      { cod_inep: 11000015, escola: "Escola Zap", cobradas: 2, estimativa: 0.1 },
      { cod_inep: 11000016, escola: "Escola Dois", cobradas: 1, estimativa: 0.05 } ] } ] },
};

describe("RedeWhatsappPage", () => {
  let salvo;
  beforeEach(() => {
    window.localStorage.clear();
    window.history.replaceState(null, "", "/rede/whatsapp");
    setSessaoToken(REDE_TOKEN);
    setApiToken(REDE_TOKEN);
    salvo = null;
  });
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
  });

  it("sem conta: diz o que falta e cadastra sem devolver o token", async () => {
    let conta = { tp_dependencia: 3, co_municipio: 1100015, configurada: false, ligado: false, modelos: MODELOS_VAZIOS };
    server.use(
      http.get("/api/rede/whatsapp", () => HttpResponse.json(conta)),
      http.put("/api/rede/whatsapp", async ({ request }) => {
        salvo = await request.json();
        conta = { ...CONTA, ligado: false, verificado_em: null, numero_exibicao: null, gasto: { precos: {}, meses: [] },
                  modelos: CONTA.modelos.map((m) => ({ ...m, situacao: null, usavel: false })) };
        return HttpResponse.json(conta);
      }),
    );
    render(RedeWhatsappPage);
    expect(await screen.findByText("O WhatsApp da rede não está cadastrado.")).toBeInTheDocument();
    await fireEvent.input(screen.getByTestId("wa-waba"), { target: { value: "9876543210" } });
    await fireEvent.input(screen.getByTestId("wa-pnid"), { target: { value: "1234567" } });
    await fireEvent.input(screen.getByTestId("wa-token"), { target: { value: "EAAG-token-secreto-1234567890" } });
    await fireEvent.input(screen.getByTestId("wa-segredo"), { target: { value: "segredo-do-app-123" } });
    await fireEvent.input(screen.getByLabelText("Convocação de reunião: nome do modelo"), { target: { value: "convite_reuniao" } });
    await fireEvent.click(screen.getByRole("button", { name: "Guardar a conta" }));
    await waitFor(() => expect(salvo).not.toBeNull());
    expect(salvo).toMatchObject({ waba_id: "9876543210", phone_number_id: "1234567", token: "EAAG-token-secreto-1234567890",
                                  modelos: { reuniao: { nome: "convite_reuniao", idioma: "pt_BR" } } });
    expect(await screen.findByText(/O que falta para ligar/)).toBeInTheDocument();
    expect(screen.getByText("Teste a conexão com a Meta.")).toBeInTheDocument();
    expect(screen.getByTestId("wa-token")).toHaveValue("");
    expect(screen.getByTestId("wa-token")).toHaveAttribute("placeholder", "Guardado. Deixe vazio para manter.");
    expect(screen.getByRole("button", { name: "Ligar para as escolas" })).toBeDisabled();
  });

  it("ligada: a frase com o gasto do mês, os modelos, o webhook e o gasto por escola", async () => {
    server.use(http.get("/api/rede/whatsapp", () => HttpResponse.json(CONTA)));
    render(RedeWhatsappPage);
    expect(await screen.findByText(/O WhatsApp da rede está ligado; em .+, R\$ 0,15 estimados em 3 mensagens cobradas de 2 escolas\./)).toBeInTheDocument();
    expect(screen.getByTestId("wa-numero")).toHaveTextContent("+55 61 99999-0000");
    expect(screen.queryByTestId("wa-form")).toBeNull();   // a conta cadastrada fica recolhida
    await fireEvent.click(screen.getByRole("button", { name: /A conta da Meta/ }));
    const sit = screen.getAllByTestId("wa-modelo-situacao");
    expect(sit[0]).toHaveTextContent("Aprovado · categoria utilidade · a escola preenche 2 campo(s)");
    expect(sit[1]).toHaveTextContent("Em análise na Meta");
    await fireEvent.click(screen.getByRole("button", { name: /O aviso de entrega da Meta/ }));
    expect(screen.getByTestId("wa-webhook")).toHaveTextContent("/api/canais/whatsapp/webhook/abc");
    const gasto = within(screen.getByTestId("wa-gasto"));
    // só a primeira letra do mês em maiúscula (o capitalize do CSS dava "De")
    expect(screen.getByTestId("wa-gasto").querySelector("summary strong").textContent).toMatch(/^[A-Z][a-zç]+ de \d{4}$/);
    expect(gasto.getByText("Escola Zap: R$ 0,10 estimados em 2 mensagens cobradas")).toBeInTheDocument();
    expect(screen.getByText(/Preço usado: utilidade R\$ 0,05 por mensagem/)).toBeInTheDocument();
  });

  it("testar a conexão mostra o erro da Meta sem o token", async () => {
    server.use(
      http.get("/api/rede/whatsapp", () => HttpResponse.json({ ...CONTA, ligado: false })),
      http.post("/api/rede/whatsapp/testar", () => HttpResponse.json({ error: "Não foi possível ler o número na Meta. Meta: Invalid OAuth access token" }, { status: 502 })),
    );
    render(RedeWhatsappPage);
    await fireEvent.click(await screen.findByRole("button", { name: "Testar a conexão" }));
    expect(await screen.findByTestId("wa-aviso")).toHaveTextContent("Invalid OAuth access token");
  });
});
