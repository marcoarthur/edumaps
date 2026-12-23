// #1050 (CV-02): o ano de referência do documento para o conselho.
import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import RedeDocumentoPage from "./RedeDocumentoPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";

const pedidos = [];
const ano = (request) => new URL(request.url).searchParams.get("ano");
function capturar() {
  pedidos.length = 0;
  server.use(
    http.get("/api/rede/mural/retiradas", ({ request }) => {
      pedidos.push(["mural", ano(request)]);
      return HttpResponse.json({ ano: Number(ano(request)), pedidos: 0, fotos: 0, em_aberto: 0, mantidos_pela_rede: 0,
        mantidos_pela_escola: 0, apagados_pela_escola: 0, fora_do_ar_pela_rede: 0, regra: "Só os totais." });
    }),
    http.get("/api/rede/pedidos/conselho", ({ request }) => {
      pedidos.push(["pedidos", ano(request)]);
      return HttpResponse.json({ ano: Number(ano(request)), pedidos: 0, escolas_pedidas: 0, respondido: 0,
        respondido_com_atraso: 0, atrasado: 0, pendente: 0 });
    }),
    http.get("/api/rede/autoavaliacao/conselho", ({ request }) => {
      pedidos.push(["autoavaliacao", ano(request)]);
      return HttpResponse.json({ ano: Number(ano(request)), escolas_rede: 4, escolas_confirmadas: 2, concluidas: 1,
        em_registro: 1, problemas_encaminhados: 0, escolas_que_encaminharam: 0 });
    }),
  );
}
const anosPedidos = (secao) => pedidos.filter(([s]) => s === secao).map(([, a]) => a);

describe("RedeDocumentoPage: o ano de referência (#1050)", () => {
  beforeEach(() => {
    window.localStorage.clear();
    setSessaoToken(REDE_TOKEN);
    setApiToken(REDE_TOKEN);
    capturar();
  });
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
    vi.useRealTimers();
  });

  it("de janeiro a março, o padrão é o ano anterior; trocar o ano refaz as três seções e vai para a URL", async () => {
    vi.useFakeTimers({ toFake: ["Date"] });
    vi.setSystemTime(new Date(2027, 1, 10));
    window.history.replaceState(null, "", "/rede/documento?para=conselho");
    render(RedeDocumentoPage);
    expect(await screen.findByTestId("doc-ano-referencia")).toHaveTextContent("Ano de referência: 2026");
    await waitFor(() => expect(anosPedidos("autoavaliacao")).toEqual(["2026"]));
    expect(anosPedidos("pedidos")).toEqual(["2026"]);
    expect(anosPedidos("mural")).toEqual(["2026"]);
    expect(await screen.findByRole("heading", { name: "A autoavaliação das escolas em 2026" })).toBeInTheDocument();
    // #1056 (AR-03): o ano do dinheiro ao lado do ano de referência
    expect(await screen.findByTestId("doc-ano-dinheiro")).toHaveTextContent(/^O dinheiro, de \d{4} quando já há dado; senão, do último ano com dado: .*\d{4}/);

    const sel = screen.getByTestId("doc-ano");
    expect([...sel.options].map((o) => o.value)).toEqual(["2027", "2026", "2025", "2024", "2023"]);
    await fireEvent.change(sel, { target: { value: "2025" } });
    expect(screen.getByTestId("doc-ano-referencia")).toHaveTextContent("Ano de referência: 2025");
    expect(new URLSearchParams(window.location.search).get("ano")).toBe("2025");
    await waitFor(() => expect(anosPedidos("autoavaliacao")).toEqual(["2026", "2025"]));
    expect(anosPedidos("pedidos")).toEqual(["2026", "2025"]);
    expect(anosPedidos("mural")).toEqual(["2026", "2025"]);
    expect(await screen.findByRole("heading", { name: "Os pedidos às escolas em 2025" })).toBeInTheDocument();
  });

  it("de abril em diante, o ano corrente; o ano da URL vale, e um ano fora da lista não", async () => {
    vi.useFakeTimers({ toFake: ["Date"] });
    vi.setSystemTime(new Date(2027, 3, 1));
    window.history.replaceState(null, "", "/rede/documento?para=conselho");
    const { unmount } = render(RedeDocumentoPage);
    expect(await screen.findByTestId("doc-ano-referencia")).toHaveTextContent("Ano de referência: 2027");
    unmount();

    window.history.replaceState(null, "", "/rede/documento?para=conselho&ano=2024");
    const r2 = render(RedeDocumentoPage);
    expect(await screen.findByTestId("doc-ano-referencia")).toHaveTextContent("Ano de referência: 2024");
    r2.unmount();

    window.history.replaceState(null, "", "/rede/documento?para=conselho&ano=1999");
    render(RedeDocumentoPage);
    expect(await screen.findByTestId("doc-ano-referencia")).toHaveTextContent("Ano de referência: 2027");
  });

  it("no modo dos planos, não há o ano de referência", async () => {
    window.history.replaceState(null, "", "/rede/documento");
    render(RedeDocumentoPage);
    await screen.findByTestId("doc-modo-planos");
    expect(screen.queryByTestId("doc-ano")).not.toBeInTheDocument();
    expect(screen.queryByTestId("doc-ano-referencia")).not.toBeInTheDocument();
  });
});
