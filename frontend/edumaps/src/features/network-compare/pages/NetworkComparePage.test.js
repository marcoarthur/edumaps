// src/features/network-compare/pages/NetworkComparePage.test.js
import { render, screen, waitFor } from "@testing-library/svelte";
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import NetworkComparePage from "./NetworkComparePage.svelte";
import {
  fetchMunicipioSuggestions,
  getNetworkMarkers,
  getNetworkPerformance,
  getNetworkSummary,
} from "../api/networkCompareApi.js";
import {
  NETWORK_MARKERS_FIXTURE,
  NETWORK_PERFORMANCE_FIXTURE,
  NETWORK_SUMMARY_FIXTURE,
} from "../mocks/fixtures.js";

vi.mock("../api/networkCompareApi.js", () => ({
  fetchMunicipioSuggestions: vi.fn(),
  getNetworkMarkers: vi.fn(),
  getNetworkPerformance: vi.fn(),
  getNetworkSummary: vi.fn(),
  getNetworkConveniadas: vi.fn(),
}));

// O motor do Carbon depende de APIs de SVG ausentes no jsdom; usa um stub
// que expõe o mesmo contrato (data/options) dos wrappers.
vi.mock("@carbon/charts-svelte", async () => {
  const stub = (await import("../__tests__/CarbonChartStub.svelte")).default;
  return {
    RadarChart: stub,
    BarChartGrouped: stub,
    DonutChart: stub,
    LineChart: stub,
  };
});

describe("NetworkComparePage", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    delete window.location;
    window.location = new URL("http://localhost/municipio/compare");
  });

  afterEach(() => {
    vi.resetAllMocks();
  });

  it("exibe estado vazio sem município selecionado", () => {
    render(NetworkComparePage);
    expect(
      screen.getByText(/Selecione um município acima/i),
    ).toBeInTheDocument();
  });

  it("carrega os dados do município da query string e exibe o banner", async () => {
    getNetworkSummary.mockResolvedValue(NETWORK_SUMMARY_FIXTURE);
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);

    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    await waitFor(() => {
      expect(
        screen.getByText(/Redes que atendem Sertãozinho/i),
      ).toBeInTheDocument();
    });

    expect(getNetworkSummary).toHaveBeenCalledWith("3551702");
    expect(getNetworkPerformance).toHaveBeenCalledWith("3551702");
    expect(getNetworkMarkers).toHaveBeenCalledWith("3551702");

    // Banner com as 4 redes (nomes também aparecem em legendas de gráfico)
    expect(screen.getAllByText("Federal").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Municipal").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Privada").length).toBeGreaterThan(0);

    // Acessório: SP · Sudeste
    expect(screen.getByText(/SP · Sudeste/)).toBeInTheDocument();

    // #516 (QX-02): as escolas do município na base de análise, com as matrículas
    expect(screen.getByTestId("link-base")).toHaveAttribute(
      "href",
      "/base-analise?uf=SP&codigo_ibge=3551702&blocos=etapas%2Cmatriculas%2Cparceria",
    );
  });

  it("avisa das privadas conveniadas com a prefeitura (#518)", async () => {
    getNetworkSummary.mockResolvedValue(NETWORK_SUMMARY_FIXTURE);
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    const nota = await screen.findByTestId("nota-conveniadas");
    expect(nota).toHaveTextContent(
      /210 matrículas em creche e 45 na pré-escola estão em 3 escolas conveniadas com a prefeitura/,
    );
    // #520 (QV-01): a soma é um teto, não a oferta pública exata.
    expect(nota).toHaveTextContent(
      /Somadas às da rede municipal, dão o máximo da oferta pública: o Censo marca a escola conveniada, não a vaga/,
    );
  });

  it("taxa de atendimento da creche e da pré-escola (#533)", async () => {
    getNetworkSummary.mockResolvedValue(NETWORK_SUMMARY_FIXTURE);
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    const creche = await screen.findByTestId("atendimento-creche");
    // 6.000 crianças, 41,8% em todas as redes, 35,1% na municipal, 38,6% com as conveniadas
    expect(creche).toHaveTextContent(/6\.000\s*41,8%\s*35,1%\s*38,6%\s*50%/);
    expect(screen.getByTestId("atendimento-pre")).toHaveTextContent(/109,0%/);
    // #547: vagas que faltam para a meta
    expect(screen.getByTestId("vagas-creche")).toHaveTextContent("494");
    expect(screen.getByTestId("vagas-pre")).toHaveTextContent("—");
    // #549: a conta pelo nome e o aviso
    expect(screen.getByTestId("atendimento-infantil")).toHaveTextContent("Matrículas na educação infantil por criança da idade");
    expect(screen.getByTestId("aviso-oficial")).toHaveTextContent("Não é o indicador oficial da meta 1 do PNE");
    expect(screen.getByTestId("atendimento-nota")).toHaveTextContent(
      /Censo Demográfico 2022 .*pode passar de 100%/,
    );
  });

  it("sem a população por idade, sem a taxa (#533)", async () => {
    getNetworkSummary.mockResolvedValue(
      NETWORK_SUMMARY_FIXTURE.map((n) => ({ ...n, populacao_0_3: null, populacao_4_5: null })),
    );
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    await screen.findByText(/Redes que atendem Sertãozinho/i);
    expect(screen.queryByTestId("atendimento-infantil")).toBeNull();
  });

  it("sem conveniadas, sem a nota (#518)", async () => {
    getNetworkSummary.mockResolvedValue(
      NETWORK_SUMMARY_FIXTURE.map((n) => ({ ...n, escolas_conveniadas: 0 })),
    );
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    await screen.findByText(/Redes que atendem Sertãozinho/i);
    expect(screen.queryByTestId("nota-conveniadas")).toBeNull();
  });

  it("liga cada rede ao seu perfil analítico", async () => {
    getNetworkSummary.mockResolvedValue(NETWORK_SUMMARY_FIXTURE);
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=3551702",
    );

    render(NetworkComparePage);

    const nav = await screen.findByRole("navigation", {
      name: "Perfil analítico das redes",
    });
    const hrefs = [...nav.querySelectorAll("a")].map((a) => a.getAttribute("href"));
    expect(hrefs).toEqual([
      ...NETWORK_SUMMARY_FIXTURE.map(
        (n) => `/municipio/perfil?codigo_ibge=3551702&dependencia=${n.codigo_rede}`,
      ),
      "/municipio/perfil?codigo_ibge=3551702",
    ]);
  });

  it("exibe mensagem de erro quando a API falha", async () => {
    getNetworkSummary.mockRejectedValue(new Error("Município sem dados"));
    getNetworkPerformance.mockResolvedValue([]);
    getNetworkMarkers.mockResolvedValue({ type: "FeatureCollection", features: [] });

    window.location = new URL(
      "http://localhost/municipio/compare?codigo_ibge=9999999",
    );

    render(NetworkComparePage);

    await waitFor(() => {
      expect(
        screen.getByText(/Erro ao carregar dados do município/i),
      ).toBeInTheDocument();
    });
  });

  it("a lista das conveniadas e a frase com a mesma contagem (#643)", async () => {
    const { getNetworkConveniadas } = await import("../api/networkCompareApi.js");
    getNetworkSummary.mockResolvedValue(NETWORK_SUMMARY_FIXTURE);
    getNetworkPerformance.mockResolvedValue(NETWORK_PERFORMANCE_FIXTURE);
    getNetworkMarkers.mockResolvedValue(NETWORK_MARKERS_FIXTURE);
    getNetworkConveniadas.mockResolvedValue({ ano_censo: 2025, sem_infantil: 1, sem_coordenada: 1, escolas: [
      { cod_inep: "1", escola: "CRECHE A", bairro: "CENTRO", esfera: "Municipal", categoria: "Filantrópica", creche: 150, pre_escola: 40, tem_coordenada: true },
      { cod_inep: "2", escola: "CRECHE B", bairro: null, esfera: "Estadual e municipal", categoria: "Confessional", creche: 60, pre_escola: 5, tem_coordenada: false },
    ] });
    window.location = new URL("http://localhost/municipio/compare?codigo_ibge=3551702");
    render(NetworkComparePage);
    const nota = await screen.findByTestId("nota-conveniadas");
    await waitFor(() => expect(nota).toHaveTextContent(/estão em 2 escolas conveniadas com a prefeitura/));
    const lista = screen.getByTestId("lista-conveniadas");
    expect(lista).toHaveTextContent("Ver as 2 escolas conveniadas com creche ou pré-escola");
    const [a, b] = screen.getAllByTestId("conveniada");
    expect(a.querySelector("a")).toHaveAttribute("href", "/escola/mercado?inep=1");
    expect(a).toHaveTextContent("Prefeitura");
    expect(b).toHaveTextContent("sem coordenada");
    expect(b).toHaveTextContent("Prefeitura e estado");
    expect(b.querySelector("a")).toHaveAttribute("href", "/escola/perfil?inep=2");
    expect(screen.getByTestId("nota-lista-conveniadas")).toHaveTextContent(
      "1 sem coordenada no Censo não aparece em nenhum mapa. 1 conveniada não tem creche nem pré-escola e fica fora da lista.");
  });
});

