// src/features/schools/pages/MercadoPontoPage.test.js
// #634 (fase 2 da #429): o mercado em volta de um ponto do mapa.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { ApiError } from "@/shared/api/client.js";

const mocks = vi.hoisted(() => ({ getMercadoPonto: vi.fn(), getMercadoMunicipio: vi.fn(), getMercadoSetores: vi.fn(), getMercadoLonge: vi.fn() }));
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

  it("#1088: o lugar marcado para a escola sem coordenada vai com a escola na consulta e no endereço", async () => {
    window.history.replaceState({}, "", "/mercado?ibge=3538006&inep=35999999&raio=1000");
    mocks.getMercadoMunicipio.mockResolvedValue({ codigo_ibge: "3538006", nome: "Pindamonhangaba", uf: "SP", bbox: [-45.6, -23, -45.3, -22.8] });
    mocks.getMercadoLonge.mockResolvedValue(null);
    mocks.getMercadoPonto.mockResolvedValue({ ...R, escola: { cod_inep: "35999999", escola: "COLEGIO SEM PONTO", rede: "privada",
      co_municipio: "3538006", tem_coordenada: false, mesmo_municipio: true },
      mesma_mantenedora: [{ cod_inep: "2", escola: "COLEGIO IRMAO", distancia_m: 700, total: 90 }] });
    render(MercadoPontoPage);
    expect(screen.getByTestId("marcar-escola")).toHaveTextContent("A escola 35999999 não tem coordenada no Censo Escolar");
    expect(screen.queryByTestId("sem-ponto")).toBeInTheDocument();
    await fireEvent.click(screen.getByTestId("clique-mapa"));
    await screen.findByTestId("ponto-municipio");
    expect(mocks.getMercadoPonto).toHaveBeenCalledWith(-22.925, -45.46, 1000, "35999999");
    expect(screen.getByTestId("marcar-escola")).toHaveTextContent("COLEGIO SEM PONTO não tem coordenada");
    expect(screen.queryByTestId("outro-municipio")).toBeNull();
    await waitFor(() => expect(window.location.search).toContain("inep=35999999"));
  });

  it("#1088: o ponto em outro município que o da escola pede para conferir", async () => {
    window.history.replaceState({}, "", "/mercado?lat=-22.925&lon=-45.46&raio=1000&inep=35999999");
    mocks.getMercadoLonge.mockResolvedValue(null);
    mocks.getMercadoPonto.mockResolvedValue({ ...R, escola: { cod_inep: "35999999", escola: "COLEGIO SEM PONTO", rede: "privada",
      co_municipio: "3549904", tem_coordenada: false, mesmo_municipio: false } });
    render(MercadoPontoPage);
    expect(await screen.findByTestId("outro-municipio")).toHaveTextContent("outro município");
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

  const L = { codigo_ibge: "3538006", municipio: "Pindamonhangaba", uf: "SP", camada: "idade_0_4", etapa: "creche", escolas_etapa: 36, escolas_entorno: 166,
    total: 10207, longe_1km: 3239, longe_2km: 589, pct_1km: 31.7, pct_2km: 5.8, setores: 369, setores_sem_dado: 3, setores_longe: ["a", "b"] };

  it("o link com o município abre a cidade e as crianças longe de uma creche (#645, #646)", async () => {
    window.history.replaceState({}, "", "/mercado?ibge=3538006&camada=idade_0_4");
    mocks.getMercadoMunicipio.mockResolvedValue({ codigo_ibge: "3538006", nome: "Pindamonhangaba", uf: "SP", bbox: [-45.7, -23.1, -45.3, -22.7] });
    mocks.getMercadoLonge.mockResolvedValue(L);
    render(MercadoPontoPage);
    expect(await screen.findByTestId("texto-longe")).toHaveTextContent(
      "Em Pindamonhangaba, cerca de 3.239 das 10.207 crianças de 0 a 4 anos (31,7%) moram a mais de 1 km de uma escola com creche; 589 (5,8%) a mais de 2 km.");
    expect(mocks.getMercadoMunicipio).toHaveBeenCalledWith("3538006");
    expect(mocks.getMercadoLonge).toHaveBeenCalledWith("3538006", "idade_0_4");
    expect(screen.getByText(/as 36 do município e 166 dos municípios vizinhos/)).toBeInTheDocument();
    expect(screen.getByTestId("destaque-n")).toHaveTextContent("2");
    await fireEvent.click(screen.getByTestId("destacar-longe"));
    expect(screen.getByTestId("destaque-n")).toHaveTextContent("0");
    await fireEvent.click(screen.getByTestId("vista-mapa"));
    expect(window.location.search).toContain("ibge=3538006");
    expect(window.location.search).toContain("c=-22.9%2C-45.4");
    expect(window.location.search).toContain("z=13");
  });

  it("#1087: com escola da etapa sem coordenada, o número é teto e a tela diz quantas ficaram fora", async () => {
    window.history.replaceState({}, "", "/mercado?ibge=1302603&camada=idade_0_4");
    mocks.getMercadoMunicipio.mockResolvedValue({ codigo_ibge: "1302603", nome: "Manaus", uf: "AM", bbox: [-60.3, -3.2, -59.8, -2.9] });
    mocks.getMercadoLonge.mockResolvedValue({ ...L, municipio: "Manaus", escolas_etapa: 173, escolas_entorno: 1, total: 153545,
      longe_1km: 40393, longe_2km: 9775, pct_1km: 26.3, pct_2km: 6.4, escolas_sem_coordenada: 137, teto: true });
    render(MercadoPontoPage);
    expect(await screen.findByTestId("texto-longe")).toHaveTextContent("Em Manaus, no máximo 40.393 das 153.545 crianças de 0 a 4 anos (26,3%)");
    expect(screen.getByTestId("longe-sem-coordenada")).toHaveTextContent(
      "137 das 310 escolas com creche do município não têm coordenada no Censo Escolar e ficam fora da conta");
    expect(screen.getByTestId("longe-sem-coordenada")).toHaveTextContent("o número é um teto");
  });

  it("#1087: sem escola fora da conta, 'cerca de' e sem o aviso", async () => {
    window.history.replaceState({}, "", "/mercado?ibge=3538006&camada=idade_0_4");
    mocks.getMercadoMunicipio.mockResolvedValue({ codigo_ibge: "3538006", nome: "Pindamonhangaba", uf: "SP", bbox: [-45.7, -23.1, -45.3, -22.7] });
    mocks.getMercadoLonge.mockResolvedValue({ ...L, escolas_sem_coordenada: 0, teto: false });
    render(MercadoPontoPage);
    expect(await screen.findByTestId("texto-longe")).toHaveTextContent("cerca de 3.239");
    expect(screen.queryByTestId("longe-sem-coordenada")).toBeNull();
  });

  it("na camada da renda, sem a conta; o ponto traz o município (#645)", async () => {
    window.history.replaceState({}, "", "/mercado?lat=-22.925&lon=-45.46&camada=renda");
    mocks.getMercadoPonto.mockResolvedValue(R);
    mocks.getMercadoLonge.mockResolvedValue(L);
    render(MercadoPontoPage);
    await screen.findByTestId("ponto-municipio");
    expect(screen.queryByTestId("longe")).toBeNull();
    expect(mocks.getMercadoLonge).not.toHaveBeenCalled();
    expect(window.location.search).toContain("ibge=3538006");
  });
});

