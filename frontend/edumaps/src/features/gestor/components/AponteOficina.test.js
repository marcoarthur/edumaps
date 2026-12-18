import { describe, it, expect, vi, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import { eventBus } from "@/shared/events";
import { OSM_EVENTS } from "../constants/osm.js";
import AponteOficina from "./AponteOficina.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { SESSION_TOKEN } from "../mocks/fixtures.js";

// #938 (rodada OF, OF-04): levantar o entorno pelo cartão da oficina
const mocks = vi.hoisted(() => ({ watchJobProgress: vi.fn() }));
vi.mock("@/shared/api/taskProgress.js", () => ({ watchJobProgress: mocks.watchJobProgress, getJobProgress: vi.fn() }));

const INEP = "60938001";
const dados = { ano: 2025, valor: 2500, por_acao: 833.33, equipamentos: [], associacoes: null };
const feature = (category, nome, distance_m) => ({ type: "Feature", geometry: { type: "Point", coordinates: [0, 0] }, properties: { category, nome, distance_m } });

describe("AponteOficina: levantar o entorno (#938)", () => {
  let pedido;
  beforeEach(() => {
    pedido = null;
    mocks.watchJobProgress.mockReset();
    mocks.watchJobProgress.mockImplementation((_id, { onDone }) => { setTimeout(onDone, 0); return () => {}; });
    eventBus.onAny(() => {});
    server.use(
      http.post(`/api/gestor/${INEP}/osm/pois`, async ({ request }) => { pedido = await request.json(); return HttpResponse.json({ job_id: 7 }, { status: 202 }); }),
      http.get(`/api/gestor/${INEP}/osm/pois`, () => HttpResponse.json({ geojson: { type: "FeatureCollection", features: [
        feature("highway=bus_stop", "Ponto", 50),
        feature("amenity=library", "Biblioteca do Bairro", 640.4),
        feature("leisure=park", null, 100),
        feature("tourism=museum", "Museu da Cidade", 320),
      ] } })),
    );
  });

  it("levanta, lista os de visita guiada pela distância e avisa o painel", async () => {
    const avisos = [];
    const parar = eventBus.on(OSM_EVENTS.DONE, (_p, ev) => avisos.push(ev));
    render(AponteOficina, { props: { dados, inep: INEP } });
    await fireEvent.click(screen.getByTestId("oficina-levantar"));
    const lista = await screen.findByTestId("oficina-equipamentos");
    expect([...lista.querySelectorAll("li")].map((l) => l.textContent.trim())).toEqual([
      "Museu da Cidade (museu, a 320 m)",
      "Biblioteca do Bairro (biblioteca, a 640 m)",
    ]);
    expect(pedido).toEqual({ raio: 1000, profiles: ["equipamentos_publicos"] });
    expect(avisos[0]).toMatchObject({ source: "AponteOficina", payload: { inep: INEP } });
    parar();
  });

  it("levantado e sem nenhum de visita: diz isso", async () => {
    server.use(http.get(`/api/gestor/${INEP}/osm/pois`, () => HttpResponse.json({ geojson: { features: [feature("highway=bus_stop", "Ponto", 50)] } })));
    render(AponteOficina, { props: { dados, inep: INEP } });
    await fireEvent.click(screen.getByTestId("oficina-levantar"));
    expect((await screen.findByTestId("oficina-sem-equipamento")).textContent).toMatch(/Nenhuma biblioteca/);
  });

  it("sem sessão de gestor: pede o login, sem quebrar", async () => {
    server.use(http.post(`/api/gestor/${INEP}/osm/pois`, () => HttpResponse.json({ error: "x" }, { status: 401 })));
    render(AponteOficina, { props: { dados, inep: INEP } });
    await fireEvent.click(screen.getByTestId("oficina-levantar"));
    expect((await screen.findByTestId("oficina-levantar-erro")).textContent).toMatch(/Entre como gestor da escola/);
  });

  it("sem o inep, fica o link para o painel", () => {
    render(AponteOficina, { props: { dados } });
    expect(screen.queryByTestId("oficina-levantar")).toBeNull();
    expect(screen.getByTestId("oficina-custo-zero").textContent).toMatch(/Equipamentos no entorno/);
  });

  it("registra a associação nas relações pelo cartão (#989)", async () => {
    setApiToken(SESSION_TOKEN);
    const comAssoc = { ...dados, associacoes: { escola_sem_ponto: 0, total: 1, longe: [], municipio_total: 5, edicao: "2026-11",
      perto: [{ cnpj: "98900001000155", nome: "Capoeira Água de Beber", razao_social: "X", area: "cultura e arte, esporte", distancia_m: 540 }] } };
    render(AponteOficina, { props: { dados: comAssoc, inep: INEP } });
    await fireEvent.click(screen.getByRole("button", { name: "Registrar nas relações" }));
    const link = await screen.findByRole("link", { name: "nas relações" });
    expect(link.getAttribute("href")).toMatch(/^\/gestor\/relacoes\/\d+$/);
    setApiToken(null);
  });
});
