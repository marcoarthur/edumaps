// src/features/chat/pages/ChatHistoricoPage.test.js
//
// Filtro por dia do histórico: clicar num dia do calendário pede a lista com
// from = to = o dia (e o fuso do navegador), mostra o aviso do filtro e a
// mensagem de dia vazio; clicar de novo ou em "Ver todas" volta à lista
// completa; busca e dia não se combinam.
import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN } from "@/features/gestor/mocks/fixtures.js";
import { diaLocal, formatarDia } from "../utils/dia.js";
import ChatHistoricoPage from "./ChatHistoricoPage.svelte";

// dia 10 do mês corrente (o calendário abre no mês atual)
const hoje = new Date();
const DIA = diaLocal(new Date(hoje.getFullYear(), hoje.getMonth(), 10));

const TODAS = [
  { id: 1, titulo: "Matrículas", created_at: "2026-10-10T13:00:00Z", msg_count: 2 },
  { id: 2, titulo: "IDEB", created_at: "2026-10-03T13:00:00Z", msg_count: 2 },
];

let pedidosLista;
let pedidosCalendario;

function pagina(items) {
  return { items, total: items.length, total_pages: items.length ? 1 : 0, page: 1, per_page: 20 };
}

beforeEach(() => {
  window.localStorage.clear();
  setSessaoToken(SESSION_TOKEN);
  setApiToken(SESSION_TOKEN);
  pedidosLista = [];
  pedidosCalendario = [];
  server.use(
    http.get("/api/chat/conversas/calendar", ({ request }) => {
      pedidosCalendario.push(new URL(request.url).searchParams);
      return HttpResponse.json({ [DIA]: 1 });
    }),
    http.get("/api/chat/conversas/search", () => HttpResponse.json(pagina([TODAS[1]]))),
    http.get("/api/chat/conversas", ({ request }) => {
      const q = new URL(request.url).searchParams;
      pedidosLista.push(q);
      if (q.get("from") === "1999-01-01") return HttpResponse.json(pagina([]));
      return HttpResponse.json(pagina(q.get("from") ? [TODAS[0]] : TODAS));
    }),
  );
});
afterEach(() => setApiToken(null));

const botaoDoDia = () => screen.findByRole("button", { name: "10 - 1 conversa(s)" });

describe("ChatHistoricoPage — filtro por dia", () => {
  it("manda o fuso do navegador no calendário e na lista", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    const tz = Intl.DateTimeFormat().resolvedOptions().timeZone;
    expect(pedidosCalendario.at(-1).get("tz")).toBe(tz);
    expect(pedidosLista.at(-1).get("tz")).toBe(tz);
    expect(pedidosLista.at(-1).get("from")).toBeNull();
  });

  it("clicar no dia filtra; clicar de novo volta a todas", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");

    await fireEvent.click(await botaoDoDia());
    await waitFor(() => expect(screen.queryByText("IDEB")).toBeNull());
    expect(pedidosLista.at(-1).get("from")).toBe(DIA);
    expect(pedidosLista.at(-1).get("to")).toBe(DIA);
    expect(pedidosLista.at(-1).get("page")).toBe("1");
    expect(screen.getByTestId("historico-filtro-dia")).toHaveTextContent(formatarDia(DIA));
    expect(await botaoDoDia()).toHaveAttribute("aria-pressed", "true");

    await fireEvent.click(await botaoDoDia());
    expect(await screen.findByText("IDEB")).toBeInTheDocument();
    expect(pedidosLista.at(-1).get("from")).toBeNull();
    expect(screen.queryByTestId("historico-filtro-dia")).toBeNull();
    expect(await botaoDoDia()).toHaveAttribute("aria-pressed", "false");
  });

  it("“Ver todas” limpa o filtro", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(await botaoDoDia());
    await screen.findByTestId("historico-filtro-dia");

    await fireEvent.click(screen.getByRole("button", { name: "Ver todas" }));
    expect(await screen.findByText("IDEB")).toBeInTheDocument();
    expect(pedidosLista.at(-1).get("from")).toBeNull();
  });

  it("dia sem conversa mostra a mensagem do dia", async () => {
    server.use(
      http.get("/api/chat/conversas", ({ request }) => {
        const q = new URL(request.url).searchParams;
        pedidosLista.push(q);
        return HttpResponse.json(pagina(q.get("from") ? [] : TODAS));
      }),
    );
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(screen.getByRole("button", { name: "11" }));
    expect(await screen.findByText(/Nenhuma conversa salva em \d{2}\/\d{2}\/\d{4}\./)).toBeInTheDocument();
  });

  // #1147 (D-HD-1): o dia e a busca se somam
  it("buscar com um dia escolhido busca dentro do dia, e a faixa diz os dois", async () => {
    const pedidos = [];
    server.use(http.get("/api/chat/conversas/search", ({ request }) => {
      pedidos.push(new URL(request.url).searchParams);
      return HttpResponse.json(pagina([TODAS[1]]));
    }));
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(await botaoDoDia());
    await screen.findByTestId("historico-filtro-dia");

    const busca = screen.getByRole("textbox", { name: "Buscar nas conversas salvas" });
    await fireEvent.input(busca, { target: { value: "ideb" } });
    await waitFor(() => expect(pedidos.length).toBeGreaterThan(0));
    expect(pedidos.at(-1).get("from")).toBe(DIA);
    expect(pedidos.at(-1).get("to")).toBe(DIA);
    expect(screen.getByTestId("historico-filtro-dia")).toHaveTextContent("casam com a busca");
    expect(await botaoDoDia()).toHaveAttribute("aria-pressed", "true");
  });

  it("escolher um dia mantém a busca e a refaz no dia; 'Ver todas' tira só o dia", async () => {
    const pedidos = [];
    server.use(http.get("/api/chat/conversas/search", ({ request }) => {
      pedidos.push(new URL(request.url).searchParams);
      return HttpResponse.json(pagina([TODAS[1]]));
    }));
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    const busca = screen.getByRole("textbox", { name: "Buscar nas conversas salvas" });
    await fireEvent.input(busca, { target: { value: "ideb" } });
    await waitFor(() => expect(pedidos.length).toBe(1));
    expect(pedidos[0].get("from")).toBeNull();

    await fireEvent.click(await botaoDoDia());
    expect(busca).toHaveValue("ideb");
    await waitFor(() => expect(pedidos.at(-1).get("from")).toBe(DIA));

    await fireEvent.click(screen.getByRole("button", { name: "Ver todas" }));
    expect(busca).toHaveValue("ideb");
    await waitFor(() => expect(pedidos.at(-1).get("from")).toBeNull());
  });
});

// #1147 (D-HD-2): além das 20, "Mostrar mais"
describe("ChatHistoricoPage — mostrar mais", () => {
  it("diz quantas casam e traz a página seguinte embaixo", async () => {
    server.use(http.get("/api/chat/conversas/search", ({ request }) => {
      const p = Number(new URL(request.url).searchParams.get("page"));
      const item = p === 1 ? TODAS[1] : TODAS[0];
      return HttpResponse.json({ items: [item], total: 2, total_pages: 2, page: p, per_page: 20 });
    }));
    render(ChatHistoricoPage);
    await screen.findByText("Matrículas");
    await fireEvent.input(screen.getByRole("textbox", { name: "Buscar nas conversas salvas" }), { target: { value: "x1" } });
    expect(await screen.findByTestId("historico-busca-total")).toHaveTextContent("2 conversas casam com a busca; mostrando 1.");
    await fireEvent.click(screen.getByTestId("historico-mostrar-mais"));
    await waitFor(() => expect(screen.queryByTestId("historico-mostrar-mais")).toBeNull());
    expect(screen.getByText("IDEB")).toBeInTheDocument();
    expect(screen.getByText("Matrículas")).toBeInTheDocument();
  });
});

describe("ChatHistoricoPage — busca única", () => {
  it("há um só campo de busca, e ele filtra a lista pelo servidor", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("Matrículas");
    expect(screen.getAllByRole("textbox")).toHaveLength(1);

    const busca = screen.getByRole("textbox", { name: "Buscar nas conversas salvas" });
    await fireEvent.input(busca, { target: { value: "ideb" } });
    expect(await screen.findByText("IDEB")).toBeInTheDocument();
    expect(screen.queryByText("Matrículas")).toBeNull();
  });

  it("com busca ativa, a paginação da lista completa some", async () => {
    server.use(
      http.get("/api/chat/conversas", () =>
        HttpResponse.json({ items: TODAS, total: 45, total_pages: 3, page: 1, per_page: 20 }),
      ),
    );
    render(ChatHistoricoPage);
    expect(await screen.findByRole("navigation", { name: "Paginação" })).toBeInTheDocument();

    await fireEvent.input(screen.getByRole("textbox", { name: "Buscar nas conversas salvas" }), {
      target: { value: "ideb" },
    });
    await waitFor(() => expect(screen.queryByRole("navigation", { name: "Paginação" })).toBeNull());
  });
});

describe("ChatHistoricoPage — resultado da busca", () => {
  it("trecho com o termo destacado (sem HTML cru) e a contagem de mensagens", async () => {
    server.use(
      http.get("/api/chat/conversas/search", () =>
        HttpResponse.json(
          pagina([
            {
              ...TODAS[1],
              msg_count: 3,
              snippet: "Há 87 escolas na <b>rede</b>",
              snippet_partes: [
                { texto: "Há 87 ", destaque: false },
                { texto: "escolas", destaque: true },
                { texto: " na <b>rede</b>", destaque: false },
              ],
            },
          ]),
        ),
      ),
    );
    render(ChatHistoricoPage);
    await screen.findByText("Matrículas");
    await fireEvent.input(screen.getByRole("textbox", { name: "Buscar nas conversas salvas" }), {
      target: { value: "escolas" },
    });

    const trecho = await screen.findByTestId("conversa-trecho");
    expect(trecho.querySelector("mark")).toHaveTextContent("escolas");
    // texto do conteúdo nunca vira HTML: "<b>" fica como texto, sem elemento <b>
    expect(trecho.querySelector("b")).toBeNull();
    expect(screen.getByText("3 mensagens")).toBeInTheDocument();
  });
});

describe("ChatHistoricoPage — exportar com dia escolhido", () => {
  let pedidosExport;
  beforeEach(() => {
    pedidosExport = [];
    server.use(
      http.get("/api/chat/conversas/export", ({ request }) => {
        pedidosExport.push(new URL(request.url).searchParams);
        return new HttpResponse("# Conversa: x\n", {
          headers: { "Content-Type": "text/markdown", "Content-Disposition": 'attachment; filename="c.md"' },
        });
      }),
    );
    // jsdom não implementa object URLs; o clique no <a download> é inofensivo
    URL.createObjectURL = vi.fn(() => "blob:x");
    URL.revokeObjectURL = vi.fn();
  });

  it("sem dia: “Exportar todas” manda all=1 sem recorte", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(screen.getByRole("button", { name: "Exportar todas (.md)" }));
    await waitFor(() => expect(pedidosExport).toHaveLength(1));
    expect(pedidosExport[0].get("all")).toBe("1");
    expect(pedidosExport[0].get("from")).toBeNull();
    // o fuso vai sempre: as datas do arquivo saem na hora local
    expect(pedidosExport[0].get("tz")).toBe(Intl.DateTimeFormat().resolvedOptions().timeZone);
  });

  it("com busca: o botão vira “Exportar as da busca” e manda o termo", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("Matrículas");
    await fireEvent.input(screen.getByRole("textbox", { name: "Buscar nas conversas salvas" }), {
      target: { value: " ideb " },
    });
    await screen.findByText("IDEB");

    expect(screen.queryByRole("button", { name: "Exportar todas (.md)" })).toBeNull();
    await fireEvent.click(screen.getByRole("button", { name: "Exportar as da busca (.md)" }));
    await waitFor(() => expect(pedidosExport).toHaveLength(1));
    const q = pedidosExport[0];
    expect(q.get("all")).toBe("1");
    expect(q.get("q")).toBe("ideb");
    expect(q.get("from")).toBeNull();
  });

  it("exportar uma conversa também manda o fuso", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(screen.getAllByRole("button", { name: "Exportar conversa" })[0]);
    await waitFor(() => expect(pedidosExport).toHaveLength(1));
    expect(pedidosExport[0].getAll("ids")).toEqual(["1"]);
    expect(pedidosExport[0].get("tz")).toBe(Intl.DateTimeFormat().resolvedOptions().timeZone);
  });

  it("com dia: o botão vira “Exportar as do dia” e manda o dia e o fuso", async () => {
    render(ChatHistoricoPage);
    await screen.findByText("IDEB");
    await fireEvent.click(await botaoDoDia());
    await screen.findByTestId("historico-filtro-dia");

    expect(screen.queryByRole("button", { name: "Exportar todas (.md)" })).toBeNull();
    await fireEvent.click(screen.getByRole("button", { name: "Exportar as do dia (.md)" }));
    await waitFor(() => expect(pedidosExport).toHaveLength(1));
    const q = pedidosExport[0];
    expect(q.get("all")).toBe("1");
    expect(q.get("from")).toBe(DIA);
    expect(q.get("to")).toBe(DIA);
    expect(q.get("tz")).toBe(Intl.DateTimeFormat().resolvedOptions().timeZone);
  });
});

describe("ChatHistoricoPage — continuar no Assistente (#1128)", () => {
  it("abrir a conversa leva ao Assistente com o id", async () => {
    render(ChatHistoricoPage);
    const abrir = await screen.findAllByTestId("conversa-abrir");
    expect(abrir[0]).toHaveAccessibleName("Abrir no Assistente: Matrículas");
    const continuar = screen.getAllByTestId("conversa-continuar");
    expect(continuar[0]).toHaveTextContent("Continuar no Assistente");
    await fireEvent.click(continuar[0]);
    expect(window.location.pathname).toBe("/chat/censo");
    expect(window.location.search).toBe("?conversa=1");
    expect(screen.queryByText(/ainda não está disponível/)).toBeNull();
    window.history.replaceState(null, "", "/");
  });
});
