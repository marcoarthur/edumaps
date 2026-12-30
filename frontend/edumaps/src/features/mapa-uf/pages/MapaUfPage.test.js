// src/features/mapa-uf/pages/MapaUfPage.test.js
// #825 (GE-01): a página do mapa da UF: os filtros no endereço, a legenda com
// o n, a frase da concentração, as regiões, a lista da classe crítica e o
// cartão do município.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { DADOS, MALHA } from "../utils/mapaUf.fixture.js";

const mocks = vi.hoisted(() => ({ getMapaUf: vi.fn(), getMalhaUf: vi.fn() }));
vi.mock("../api/mapaUfApi.js", () => ({ getMapaUf: mocks.getMapaUf, getMalhaUf: mocks.getMalhaUf }));
vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("@/features/contexto-ideb/components/__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

vi.mock("@/features/fontes/components/FonteDado.svelte", async () => ({
  default: (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default,
}));

import MapaUfPage from "./MapaUfPage.svelte";

describe("MapaUfPage (#825)", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mocks.getMapaUf.mockResolvedValue(DADOS);
    mocks.getMalhaUf.mockResolvedValue(MALHA);
  });
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem UF: pede a UF e não chama a API", async () => {
    render(MapaUfPage);
    expect(await screen.findByTestId("escolha-uf")).toBeTruthy();
    expect(mocks.getMapaUf).not.toHaveBeenCalled();
  });

  it("com a UF no endereço: o título, a legenda com o n, a frase e as regiões", async () => {
    window.history.replaceState({}, "", "/uf/mapa?uf=sp&indicador=geracao_futura");
    render(MapaUfPage);
    expect((await screen.findByTestId("mapa-titulo")).textContent).toContain("até o último ano nascido (2025 a 2029)");
    expect(mocks.getMapaUf).toHaveBeenCalledWith({ uf: "SP", rede: "municipal", indicador: "geracao_futura", etapa: null });
    expect(mocks.getMalhaUf).toHaveBeenCalledWith("SP");
    const classes = screen.getAllByTestId("legenda-classe");
    expect(classes).toHaveLength(5);
    expect(classes[0].textContent).toContain("queda de 15% ou mais");
    expect(classes[0].textContent).toContain("2");
    expect(screen.getByTestId("legenda-sem-dado").textContent).toBe("1");
    expect(screen.getByTestId("mapa-uf-concentracao").textContent).toContain("se concentra na região de São Paulo");
    expect(screen.getAllByTestId("linha-regiao")).toHaveLength(2);
    expect(window.location.search).toBe("?uf=SP&indicador=geracao_futura&etapa=pre_escola");
  });

  it("#825: o IDEB contra o INSE: a reta com o n e o R², o resíduo com sinal e o esperado no cartão", async () => {
    const m = (cod, nome, valor, classe, ideb, inse, esperado, escolas) => ({ codigo_ibge: cod, municipio: nome, cd_rgint: "3510", nm_rgint: "Campinas", valor, classe, ideb, inse, esperado, escolas });
    mocks.getMapaUf.mockResolvedValue({
      ...DADOS, indicador: "ideb_inse", rotulo: "O IDEB da rede municipal contra o esperado pelo INSE", unidade: "ideb", etapa: "anos_iniciais",
      rotulo_etapa: "Anos iniciais", periodo: { edicao: 2023 }, quebras: [-0.6, -0.2, 0.2, 0.6],
      explica: "Não é efeito da gestão.",
      reta: { versao: "ideb-inse-uf-v1", n: 334, a: -0.2732, b: 1.2542, r2: 0.18, min_escolas: 3, min_redes: 10, edicao: 2023 },
      municipios: [m("3509502", "Campinas", -0.85, 1, 5.7, 5.44, 6.55, 39)],
      concentracao: null,
    });
    window.history.replaceState({}, "", "/uf/mapa?uf=SP&indicador=ideb_inse");
    render(MapaUfPage);
    expect(await screen.findByTestId("mapa-reta")).toHaveTextContent("A reta das 334 redes da UF com 3 escolas ou mais com IDEB e INSE: R² 0,18. O INSE explica 18%");
    const itens = await screen.findAllByTestId("critico");
    expect(itens[0].textContent).toContain("−0,85 ponto do IDEB");
    await fireEvent.click(itens[0].querySelector("button"));
    expect(screen.getByTestId("cartao-municipio")).toHaveTextContent("IDEB 5,70; o esperado pelo INSE 5,44 seria 6,55 (39 escolas)");
  });

  it("a lista da classe crítica abre o cartão do município com os links", async () => {
    window.history.replaceState({}, "", "/uf/mapa?uf=SP");
    render(MapaUfPage);
    const itens = await screen.findAllByTestId("critico");
    expect(itens.map((i) => i.textContent)).toEqual([expect.stringContaining("Diadema"), expect.stringContaining("Santo André")]);
    expect(itens[0].textContent).toContain("−21,2%");
    await fireEvent.click(itens[0].querySelector("button"));
    const cartao = screen.getByTestId("cartao-municipio");
    expect(cartao.textContent).toContain("Região intermediária de São Paulo");
    expect([...cartao.querySelectorAll("a")].map((a) => a.getAttribute("href")))
      .toEqual(["/municipio/comparar-redes?uf=SP&destaque=3513801", "/municipio/perfil?codigo_ibge=3513801", "/municipio/contexto-ideb?codigo_ibge=3513801"]);
  });

  it("trocar o indicador recarrega sem a etapa e sem pedir a malha de novo", async () => {
    window.history.replaceState({}, "", "/uf/mapa?uf=SP");
    render(MapaUfPage);
    const sel = await screen.findByTestId("filtro-indicador");
    mocks.getMapaUf.mockResolvedValue({ ...DADOS, indicador: "ideb", escala: "quintis", etapa: "anos_iniciais", rotulo: "O IDEB da rede municipal",
      rotulo_etapa: "Anos iniciais", periodo: { edicao: 2023 }, concentracao: null });
    await fireEvent.change(sel, { target: { value: "ideb" } });
    await waitFor(() => expect(mocks.getMapaUf).toHaveBeenLastCalledWith({ uf: "SP", rede: "municipal", indicador: "ideb", etapa: null }));
    expect(mocks.getMalhaUf).toHaveBeenCalledTimes(1);
    expect((await screen.findByTestId("mapa-titulo")).textContent).toBe("O IDEB da rede municipal, anos iniciais (IDEB 2023)");
    expect(screen.getByTestId("filtro-etapa")).toBeTruthy();
    expect(screen.queryByTestId("mapa-uf-concentracao")).toBeNull();
  });

  it("a rede estadual (#826): o seletor recarrega sem indicador, o endereço leva a rede e o cartão abre só o contexto da rede estadual", async () => {
    window.history.replaceState({}, "", "/uf/mapa?uf=SP&indicador=geracao_futura");
    render(MapaUfPage);
    const sel = await screen.findByTestId("filtro-rede");
    const EST = { ...DADOS, rede: "estadual", rotulo_rede: "Rede estadual", indicador: "ideb", escala: "quintis", etapa: "anos_iniciais",
      rotulo: "O IDEB da rede estadual", rotulo_etapa: "Anos iniciais", periodo: { edicao: 2023 },
      municipios: DADOS.municipios.map((m) => ({ ...m, escolas: 3 })),
      indicadores: [{ id: "matriculas", rotulo: "A matrícula da rede estadual", etapas: [] },
        { id: "ideb", rotulo: "O IDEB da rede estadual", etapas: [{ id: "anos_iniciais", rotulo: "Anos iniciais" }, { id: "medio", rotulo: "Ensino médio" }] }] };
    mocks.getMapaUf.mockResolvedValue(EST);
    await fireEvent.change(sel, { target: { value: "estadual" } });
    await waitFor(() => expect(mocks.getMapaUf).toHaveBeenLastCalledWith({ uf: "SP", rede: "estadual", indicador: null, etapa: null }));
    expect((await screen.findByTestId("mapa-titulo")).textContent).toBe("O IDEB da rede estadual, anos iniciais (IDEB 2023)");
    expect(window.location.search).toBe("?uf=SP&rede=estadual&indicador=ideb&etapa=anos_iniciais");
    expect([...screen.getByTestId("filtro-indicador").querySelectorAll("option")].map((o) => o.value)).toEqual(["matriculas", "ideb"]);
    await fireEvent.click(screen.getAllByTestId("critico")[0].querySelector("button"));
    const cartao = await screen.findByTestId("cartao-municipio");
    expect(cartao.textContent).toContain("média de 3 escolas estaduais com IDEB");
    expect([...cartao.querySelectorAll("a")].map((x) => x.getAttribute("href")))
      .toEqual(["/municipio/contexto-ideb?codigo_ibge=3513801&rede=estadual"]);
  });

  it("a rede estadual vem do endereço", async () => {
    window.history.replaceState({}, "", "/uf/mapa?uf=SP&rede=estadual");
    render(MapaUfPage);
    await waitFor(() => expect(mocks.getMapaUf).toHaveBeenCalledWith({ uf: "SP", rede: "estadual", indicador: null, etapa: null }));
  });
});

// #1145 (TM-01): o roteiro do mapa aponta para o markup real
import { seletorDoAlvo } from "@/shared/tour/tourManager.svelte.js";
import tourMapa from "@/shared/tour/tours/mapaUf.js";
describe("tour mapa-uf × markup (#1145)", () => {
  it("com a UF, todos os alvos existem; sem ela, o de prontoQuando já existe", async () => {
    window.history.replaceState({}, "", "/uf/mapa");
    const sem = render(MapaUfPage);
    expect(sem.container.querySelector(seletorDoAlvo(tourMapa.prontoQuando))).not.toBeNull();
    sem.unmount();
    window.history.replaceState({}, "", "/uf/mapa?uf=sp&indicador=geracao_futura");
    const { container } = render(MapaUfPage);
    await screen.findByTestId("mapa-uf-regioes");
    expect(tourMapa.passos.map((p) => p.alvo).filter((a) => !container.querySelector(seletorDoAlvo(a)))).toEqual([]);
  });
});
