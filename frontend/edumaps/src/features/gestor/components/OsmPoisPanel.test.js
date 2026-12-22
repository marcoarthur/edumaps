import { describe, it, expect, vi, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import OsmPoisPanel from "./OsmPoisPanel.svelte";
import { eventBus } from "@/shared/events";
import {
  OSM_POIS_STATUS_RECENT_FIXTURE,
  OSM_POIS_STATUS_PENDING_JOB_FIXTURE,
} from "../mocks/osmFixtures.js";

const mocks = vi.hoisted(() => ({
  watchJobProgress: vi.fn(() => () => {}),
  getJobProgress: vi.fn(),
}));

vi.mock("@/shared/api/taskProgress.js", () => ({
  watchJobProgress: mocks.watchJobProgress,
  getJobProgress: mocks.getJobProgress,
}));

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("./__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

describe("OsmPoisPanel", () => {
  beforeEach(() => {
    mocks.watchJobProgress.mockReset();
    mocks.watchJobProgress.mockImplementation(() => () => {});
    // absorve os eventos emitidos (evita o aviso de evento "órfão" em DEV)
    eventBus.onAny(() => {});
  });

  it("renderiza catálogos, raio e estado vazio", async () => {
    render(OsmPoisPanel, { inep: "11000040" });

    expect(
      await screen.findByText("Equipamentos no entorno (OSM)"),
    ).toBeInTheDocument();
    // aguarda o status carregar (o botão só aparece depois)
    expect(
      await screen.findByRole("button", { name: /Buscar equipamentos/ }),
    ).toBeEnabled();
    expect(screen.getByText("Transporte")).toBeInTheDocument();
    expect(screen.getByText("Saúde")).toBeInTheDocument();
    expect(screen.getByText(/Raio do buffer/)).toBeInTheDocument();
    expect(
      screen.getByText(/Nenhum equipamento carregado ainda/),
    ).toBeInTheDocument();
    // sem escola/feições não há mapa
    expect(screen.queryByTestId("leaflet-map-stub")).not.toBeInTheDocument();
  });

  it("dispara a busca e acompanha o progresso até concluir", async () => {
    let handlers = null;
    mocks.watchJobProgress.mockImplementation((_id, h) => {
      handlers = h;
      return () => {};
    });
    render(OsmPoisPanel, { inep: "11000040" });
    await screen.findByText("Equipamentos no entorno (OSM)");

    await fireEvent.click(await screen.findByRole("button", { name: /Buscar equipamentos/ }));

    await waitFor(() => expect(mocks.watchJobProgress).toHaveBeenCalled());
    expect(mocks.watchJobProgress.mock.calls[0][0]).toBe(1); // job_id do MSW

    handlers.onProgress({ percent: 50, message: "Processando feições (1/2)" });
    expect(
      await screen.findByText(/50% — Processando feições/),
    ).toBeInTheDocument();

    handlers.onDone();
    await waitFor(() =>
      expect(screen.getByRole("button", { name: /Buscar equipamentos/ })).toBeEnabled(),
    );
  });

  it("pede confirmação quando os dados são recentes (< 7 dias)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/osm/pois", () =>
        HttpResponse.json(OSM_POIS_STATUS_RECENT_FIXTURE),
      ),
    );
    render(OsmPoisPanel, { inep: "11000040" });

    // carrega o status recente e mostra o resumo (categoria em PT)
    expect(await screen.findByText(/Atualizado em/)).toBeInTheDocument();
    expect(screen.getByText("Terminal de ônibus")).toBeInTheDocument();
    expect(screen.getByText("Ponto de ônibus")).toBeInTheDocument();

    // mapa com a escola + POIs e legenda com toggle por categoria
    expect(screen.getByTestId("leaflet-map-stub")).toBeInTheDocument();
    const toggle = screen.getByRole("checkbox", { name: /Terminal de ônibus/ });
    expect(toggle).toBeChecked();
    await fireEvent.click(toggle);
    expect(toggle).not.toBeChecked();

    await fireEvent.click(await screen.findByRole("button", { name: /Buscar equipamentos/ }));

    const dialog = await screen.findByRole("dialog", { name: "Confirmar atualização" });
    expect(dialog).toBeInTheDocument();
    expect(screen.getByText(/Os dados são recentes/)).toBeInTheDocument();

    // cancelar fecha sem disparar
    await fireEvent.click(screen.getByRole("button", { name: "Cancelar" }));
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(mocks.watchJobProgress).not.toHaveBeenCalled();
  });

  it("trava a interface quando já há um job enfileirado", async () => {
    server.use(
      http.get("/api/gestor/:codInep/osm/pois", () =>
        HttpResponse.json(OSM_POIS_STATUS_PENDING_JOB_FIXTURE),
      ),
    );
    render(OsmPoisPanel, { inep: "11000040" });

    await waitFor(() => expect(mocks.watchJobProgress).toHaveBeenCalledWith(42, expect.anything()));
    expect(screen.getByRole("button", { name: /Buscando/ })).toBeDisabled();
    expect(screen.getByText(/Acompanhando a busca em andamento/)).toBeInTheDocument();
  });

  it("mostra o erro assim que a tarefa falha", async () => {
    mocks.watchJobProgress.mockImplementation((_id, h) => {
      h.onError("Overpass indisponível no momento.");
      return () => {};
    });
    render(OsmPoisPanel, { inep: "11000040" });
    await screen.findByText("Equipamentos no entorno (OSM)");

    await fireEvent.click(await screen.findByRole("button", { name: /Buscar equipamentos/ }));

    expect(
      await screen.findByText(/Overpass indisponível no momento/),
    ).toBeInTheDocument();
    expect(screen.getByRole("button", { name: /Buscar equipamentos/ })).toBeEnabled();
  });

  it("pede login quando não há sessão do gestor (401)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/osm/pois", () =>
        HttpResponse.json({ error: "Faça login como gestor." }, { status: 401 }),
      ),
    );
    render(OsmPoisPanel, { inep: "11000040" });

    expect(
      await screen.findByText(/Entre como gestor desta escola/),
    ).toBeInTheDocument();
    expect(
      screen.queryByRole("button", { name: /Buscar equipamentos/ }),
    ).not.toBeInTheDocument();
  });

  it("#938: recarrega quando o cartão da oficina termina o levantamento", async () => {
    let n = 0;
    server.use(http.get("/api/gestor/11000040/osm/pois", () => { n += 1; return HttpResponse.json(OSM_POIS_STATUS_RECENT_FIXTURE); }));
    render(OsmPoisPanel, { inep: "11000040" });
    await waitFor(() => expect(n).toBe(1));
    eventBus.emit("gestor/osm-pois-done", { inep: "11000040" }, { source: "AponteOficina" });
    await waitFor(() => expect(n).toBe(2));
    eventBus.emit("gestor/osm-pois-done", { inep: "99" }, { source: "AponteOficina" });
    await new Promise((r) => setTimeout(r, 20));
    expect(n).toBe(2);
  });

  // #1028: a confiabilidade do mapa
  it("sem a medida das vias, convida a medir; com pouca via, avisa", async () => {
    server.use(http.get("/api/gestor/:inep/osm/pois", () => HttpResponse.json({
      ...OSM_POIS_STATUS_RECENT_FIXTURE, completude_malha: { valor: null, extraido: 0, unidade: "m/km²", raio: 500 } })));
    const { unmount } = render(OsmPoisPanel, { inep: "11000040" });
    expect(await screen.findByTestId("osm-confiabilidade")).toHaveTextContent("ainda não foi medida");
    unmount();
    server.use(http.get("/api/gestor/:inep/osm/pois", () => HttpResponse.json({
      ...OSM_POIS_STATUS_RECENT_FIXTURE, profiles: ["transporte", "malha_viaria"], raio: 500,
      completude_malha: { valor: 3200, extraido: 1, unidade: "m/km²", raio: 500 } })));
    render(OsmPoisPanel, { inep: "11000040" });
    const p = await screen.findByTestId("osm-confiabilidade");
    expect(p).toHaveAttribute("data-nivel", "baixa");
    expect(p).toHaveTextContent("Pouca via mapeada em volta da escola (3,2 km por km², num raio de 500 m)");
    expect(screen.getByTestId("osm-medir-vias")).toBeChecked();
  });

  it("medir as vias põe o perfil na busca e prende o raio entre 500 m e 1 km", async () => {
    let corpo = null;
    server.use(
      http.get("/api/gestor/:inep/osm/pois", () => HttpResponse.json({ ...OSM_POIS_STATUS_RECENT_FIXTURE, updated_at: null, raio: 3000 })),
      http.post("/api/gestor/:inep/osm/pois", async ({ request }) => { corpo = await request.json(); return HttpResponse.json({ job_id: 7 }, { status: 202 }); }),
    );
    render(OsmPoisPanel, { inep: "11000040" });
    await fireEvent.click(await screen.findByTestId("osm-medir-vias"));
    expect(screen.getByLabelText(/Raio do buffer/)).toHaveAttribute("max", "1000");
    await fireEvent.click(screen.getByRole("button", { name: /Buscar equipamentos/ }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo.profiles).toEqual(["transporte", "malha_viaria"]);
    expect(corpo.raio).toBe(1000);
  });

  // #1044 (OE-03): com o raio de 500 m a 1 km, a medida das vias vem marcada
  it("com o raio na faixa, as vias vêm marcadas, mesmo depois de uma busca antiga sem elas; desmarcar tira da busca", async () => {
    let corpo = null;
    server.use(
      http.get("/api/gestor/:inep/osm/pois", () => HttpResponse.json({ ...OSM_POIS_STATUS_RECENT_FIXTURE, updated_at: null, profiles: ["transporte"], raio: 1000 })),
      http.post("/api/gestor/:inep/osm/pois", async ({ request }) => { corpo = await request.json(); return HttpResponse.json({ job_id: 7 }, { status: 202 }); }),
    );
    render(OsmPoisPanel, { inep: "11000040" });
    const caixa = await screen.findByTestId("osm-medir-vias");
    await waitFor(() => expect(caixa).toBeChecked());
    await fireEvent.click(caixa);
    expect(caixa).not.toBeChecked();
    await fireEvent.click(screen.getByRole("button", { name: /Buscar equipamentos/ }));
    await waitFor(() => expect(corpo).not.toBeNull());
    expect(corpo.profiles).toEqual(["transporte"]);
  });

  it("com o raio acima de 1 km, as vias não vêm marcadas", async () => {
    server.use(http.get("/api/gestor/:inep/osm/pois", () => HttpResponse.json({ ...OSM_POIS_STATUS_RECENT_FIXTURE, profiles: ["transporte"], raio: 3000 })));
    render(OsmPoisPanel, { inep: "11000040" });
    const caixa = await screen.findByTestId("osm-medir-vias");
    await waitFor(() => expect(screen.getByLabelText(/Raio do buffer/)).toHaveValue("3000"));
    expect(caixa).not.toBeChecked();
  });
});
