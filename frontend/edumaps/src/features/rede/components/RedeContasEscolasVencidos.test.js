import { describe, it, expect, beforeEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { resetRedeMock } from "../mocks/redeHandlers.js";
import RedeContasEscolas from "./RedeContasEscolas.svelte";

// #1048 (CV-01): o convite vencido na lista e o reenvio em lote.
const escola = (cod, nome, contas) => ({ cod_inep: cod, nome, municipio: "Porto Velho", uf: "RO", situacao: "convite_pendente",
  rotulo: "convidada (link ainda não usado)", ultimo_acesso_em: null, contas });
const convidada = (id, nome, vencido) => ({ id, nome, cargo: "Diretora", situacao: "convite_pendente", rotulo: "convidada (link ainda não usado)",
  convite_email_em: "2026-12-10T10:00:00-03:00", convite_email_falhou: false, convite_vencido: vencido,
  convite_expira_em: vencido ? "2026-12-17T10:00:00-03:00" : "2026-12-29T10:00:00-03:00" });
const lista = (vencidos, email_pronto = true) => ({
  totais: { escolas: 2, confirmada: 0, a_confirmar: 0, convite_pendente: 2, sem_conta: 0, entraram_7d: 0, convites_vencidos: vencidos },
  escolas: [escola(11000023, "EMEF Rede Um", [convidada(901, "Ana", vencidos > 0)]), escola(11000031, "EMEF Rede Dois", [convidada(902, "Bia", false)])],
  email_pronto,
});

describe("RedeContasEscolas: o convite vencido (#1048)", () => {
  beforeEach(() => {
    resetRedeMock();
    setApiToken(REDE_TOKEN);
  });

  it("a lista diz o convite vencido e reenvia a todos de uma vez", async () => {
    let n = 1;
    server.use(
      http.get("/api/rede/contas-escolas", () => HttpResponse.json(lista(n))),
      http.post("/api/rede/contas-escolas/convites-vencidos/reenviar", () => { n = 0; return HttpResponse.json({ enfileirados: 1 }, { status: 202 }); }),
    );
    render(RedeContasEscolas);
    const aviso = await screen.findByTestId("contas-vencidos");
    expect(aviso).toHaveTextContent("1 convite com o link vencido");
    const venc = screen.getAllByTestId("conta-convite-vencido");
    expect(venc).toHaveLength(1);
    expect(venc[0]).toHaveTextContent("O link venceu em 17/12/2026.");
    await fireEvent.click(within(aviso).getByRole("button", { name: "Reenviar a esta convidada" }));
    expect(await within(screen.getByTestId("contas-vencidos")).findByText(/1 convite reenviado: os e-mails estão na fila/)).toBeInTheDocument();
    expect(screen.queryAllByTestId("conta-convite-vencido")).toHaveLength(0);
  });

  it("a recarga antes do job (o link novo nasce nele) ainda conta o vencido: a tela confirma o reenvio", async () => {
    server.use(
      http.get("/api/rede/contas-escolas", () => HttpResponse.json(lista(1))),
      http.post("/api/rede/contas-escolas/convites-vencidos/reenviar", () => HttpResponse.json({ enfileirados: 1 }, { status: 202 })),
    );
    render(RedeContasEscolas);
    const aviso = await screen.findByTestId("contas-vencidos");
    await fireEvent.click(within(aviso).getByRole("button", { name: "Reenviar a esta convidada" }));
    expect(await within(screen.getByTestId("contas-vencidos")).findByText(/1 convite reenviado/)).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Reenviar a esta convidada" })).not.toBeInTheDocument();
    expect(screen.queryAllByTestId("conta-convite-vencido")).toHaveLength(0);
    expect(screen.getAllByTestId("conta-convite-email")[0]).toHaveTextContent("E-mail do convite na fila.");
  });

  it("no plural, e sem o e-mail da plataforma o botão fica desligado", async () => {
    const l = lista(1, false);
    l.totais.convites_vencidos = 2;
    l.escolas[1].contas[0] = convidada(902, "Bia", true);
    server.use(http.get("/api/rede/contas-escolas", () => HttpResponse.json(l)));
    render(RedeContasEscolas);
    const aviso = await screen.findByTestId("contas-vencidos");
    expect(aviso).toHaveTextContent("2 convites com o link vencido");
    expect(within(aviso).getByRole("button", { name: "Reenviar a todas as 2" })).toBeDisabled();
    expect(aviso).toHaveTextContent("O e-mail da plataforma não está configurado");
  });

  it("sem convite vencido, nada aparece", async () => {
    server.use(http.get("/api/rede/contas-escolas", () => HttpResponse.json(lista(0))));
    render(RedeContasEscolas);
    await screen.findByTestId("contas-totais");
    expect(screen.queryByTestId("contas-vencidos")).not.toBeInTheDocument();
  });
});
