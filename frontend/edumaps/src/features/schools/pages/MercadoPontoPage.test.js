// src/features/schools/pages/MercadoPontoPage.test.js
// #634 (fase 2 da #429): o mercado em volta de um ponto do mapa.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { ApiError } from "@/shared/api/client.js";

const mocks = vi.hoisted(() => ({ getMercadoPonto: vi.fn(), getMercadoMunicipio: vi.fn(), getMercadoSetores: vi.fn() }));
vi.mock("../api/schoolApi.js", () => mocks);
vi.mock("../api/autocompleteApi.js", () => ({ fetchMunicipioSuggestions: vi.fn().mockResolvedValue([]) }));
vi.mock("../components/mercado/MercadoPontoMap.svelte", async () => ({
  default: (await import("../components/mercado/__tests__/MapaPontoStub.svelte")).default,
}));

import MercadoPontoPage from "./MercadoPontoPage.svelte";

const R = {
  ponto: { latitude: -22.925, longitude: -45.46 }, municipio: { codigo_ibge: "3538006", nome: "Pindamonhangaba", uf: "SP" },
  raio_m: 1000, raios: [500, 1000, 2000], ano_censo: 2025, ano_matriculas: 2025,
  demanda: { setores: 30, setores_sem_idade: 0, pop_total: 12000, idade_0_4: 403, idade_5_9: 500, idade_10_14: 520, idade_15_19: 600,
    renda_media: 4200, renda_mediana: 3100 },
  oferta: [{ rede: "privada", escolas: 1, creche: 10, pre_escola: 20, anos_iniciais: 0, anos_finais: 0, medio: 0, eja: 0, total: 30 }],
  escolas_no_raio: 1,
  concorrentes: [{ cod_inep: "1", escola: "CRECHE X", conveniada: false, distancia_m: 300, creche: 10, pre_escola: 20, anos_iniciais: 0,
    anos_finais: 0, medio: 0, outras: 0, total: 30, indices: null }],
  mesma_mantenedora: [], indices_escola: null, indices_versao: "indices-v7", publicas: [], privadas_sem_coordenada: 0,
};

describe("MercadoPontoPage (#634)", () => {
  beforeEach(() => vi.clearAllMocks());
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem ponto: pede o clique; o clique carrega a leitura e põe o ponto no endereço", async () => {
    window.history.replaceState({}, "", "/mercado");
    mocks.getMercadoPonto.mockResolvedValue(R);
    render(MercadoPontoPage);
    expect(screen.getByTestId("sem-ponto")).toBeInTheDocument();
    await fireEvent.click(screen.getByTestId("clique-mapa"));
    expect(await screen.findByTestId("ponto-municipio")).toHaveTextContent("Ponto em Pindamonhangaba (SP) · -22.92500, -45.46000 · raio de 1 km");
    expect(mocks.getMercadoPonto).toHaveBeenCalledWith(-22.925, -45.46, 1000);
    expect(screen.getByTestId("texto-demanda")).toHaveTextContent("Num raio de 1 km do ponto moram cerca de 12.000 pessoas, 403 delas com 0 a 4 anos");
    expect(screen.getByText(/escola em funcionamento num raio de 1 km do ponto/)).toBeInTheDocument();
    expect(screen.queryByTestId("referencia")).toBeNull();
    await waitFor(() => expect(window.location.search).toContain("lat=-22.925"));
    expect(window.location.search).toContain("raio=1000");
  });

  it("abre do endereço com o ponto, o raio e a camada; trocar o raio recarrega", async () => {
    window.history.replaceState({}, "", "/mercado?lat=-22.925&lon=-45.46&raio=500&camada=renda");
    mocks.getMercadoPonto.mockImplementation((la, lo, r) => Promise.resolve({ ...R, raio_m: r }));
    render(MercadoPontoPage);
    await screen.findByTestId("ponto-municipio");
    expect(mocks.getMercadoPonto).toHaveBeenCalledWith(-22.925, -45.46, 500);
    expect(screen.getByTestId("camada")).toHaveValue("renda");
    await fireEvent.click(screen.getByTestId("raio-2000"));
    await waitFor(() => expect(window.location.search).toContain("raio=2000"));
  });

  it("a legenda da camada em 5 classes e o sem dado", async () => {
    window.history.replaceState({}, "", "/mercado");
    render(MercadoPontoPage);
    await fireEvent.click(screen.getByTestId("legenda-mapa"));
    const l = screen.getByTestId("legenda-camada");
    expect(l).toHaveTextContent("Crianças de 0 a 4 anos por km²:");
    expect(l).toHaveTextContent("até 10");
    expect(l).toHaveTextContent("40 a 80");
    expect(l).toHaveTextContent("mais de 80");
    expect(l).toHaveTextContent("sem dado");
    // #641: os pontos são as escolas da etapa da camada na área
    expect(screen.getByTestId("legenda-oferta")).toHaveTextContent("Pontos: 23 escolas com creche e pré-escola na área (tamanho pelas matrículas):");
    expect(screen.getByTestId("legenda-oferta")).toHaveTextContent("pública");
  });

  it("ponto fora do Brasil: a mensagem do servidor", async () => {
    window.history.replaceState({}, "", "/mercado?lat=-30&lon=-40");
    mocks.getMercadoPonto.mockRejectedValue(new ApiError("O ponto não cai em nenhum município do Brasil", { status: 404 }));
    render(MercadoPontoPage);
    expect(await screen.findByRole("alert")).toHaveTextContent("O ponto não cai em nenhum município do Brasil");
  });
});
