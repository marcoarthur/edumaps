// src/features/schools/pages/MercadoPage.test.js
// #429 (AN-10 da P3): o mercado em volta da escola.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { ApiError } from "@/shared/api/client.js";

const mocks = vi.hoisted(() => ({ getSchoolMercado: vi.fn() }));
vi.mock("../api/schoolApi.js", () => ({ getSchoolMercado: mocks.getSchoolMercado }));
vi.mock("../components/mercado/MercadoMap.svelte", async () => ({
  default: (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default,
}));

import MercadoPage from "./MercadoPage.svelte";
import { MERCADO, PUBLICAS, concorrenteEtapas } from "../utils/mercadoEtapas.fixture.js";

const M = (raio = 1000) => ({
  escola: { cod_inep: "35004681", escola: "SENAC PINDAMONHANGABA", rede: "privada", bairro: "SANTANA", latitude: -22.9, longitude: -45.4 },
  raio_m: raio, raios: [500, 1000, 2000], ano_censo: 2025, ano_matriculas: 2025,
  demanda: { setores: 38, setores_sem_idade: 3, pop_total: 13416, idade_0_4: 779, idade_5_9: 794, idade_10_14: 791, idade_15_19: 760,
    renda_media: 3676, renda_mediana: 2846 },
  oferta: [
    { rede: "municipal", escolas: 5, creche: 121, pre_escola: 349, anos_iniciais: 934, anos_finais: 0, medio: 0, eja: 9, total: 1413 },
    { rede: "privada", escolas: 2, creche: 9, pre_escola: 12, anos_iniciais: 0, anos_finais: 0, medio: 196, eja: 0, total: 905 },
    { rede: "privada_conveniada", escolas: 1, creche: 0, pre_escola: 0, anos_iniciais: 113, anos_finais: 19, medio: 0, eja: 0, total: 132 },
  ],
  escolas_no_raio: 11,
  concorrentes: [
    { cod_inep: "1", escola: "COLEGIO A", conveniada: false, categoria: "Particular", distancia_m: 800, creche: 9, pre_escola: 12, anos_iniciais: 0, anos_finais: 0, medio: 0, total: 21 },
    { cod_inep: "2", escola: "ESCOLA B", conveniada: true, categoria: "Filantrópica", distancia_m: 450, creche: 0, pre_escola: 0, anos_iniciais: 113, anos_finais: 19, medio: 0, total: 132 },
  ],
  publicas: [], privadas_sem_coordenada: 4,
});

describe("MercadoPage (#429)", () => {
  beforeEach(() => vi.clearAllMocks());
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("a demanda, a tabela por faixa, a oferta e os concorrentes", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    mocks.getSchoolMercado.mockResolvedValue(M());
    render(MercadoPage);
    expect(await screen.findByTestId("texto-demanda")).toHaveTextContent(
      "Num raio de 1 km da escola moram cerca de 13.416 pessoas, 779 delas com 0 a 4 anos e 794 com 5 a 9 anos; a renda média do responsável pelo domicílio é de R$ 3.676 (mediana R$ 2.846).");
    const linha04 = screen.getByText("0 a 4 anos").closest("tr");
    expect(linha04).toHaveTextContent("779");
    expect(linha04).toHaveTextContent("creche e pré-escola");
    expect(linha04).toHaveTextContent("491");   // 121+349 + 9+12
    expect(linha04).toHaveTextContent("21");    // só privadas
    expect(screen.getByText(/3 sem a idade \(célula suprimida pelo IBGE\)/)).toBeInTheDocument();
    expect(screen.getByTestId("oferta-privada_conveniada")).toHaveTextContent("Privada conveniada");
    expect(screen.getByTestId("texto-concorrentes")).toHaveTextContent(
      "2 escolas privadas concorrentes num raio de 1 km (153 matrículas); 1 conveniada com o poder público. 4 escolas privadas do município não têm coordenada no Censo e não entram na conta.");
    expect(screen.getAllByTestId("concorrente").map((r) => r.querySelector("a").textContent)).toEqual(["ESCOLA B", "COLEGIO A"]);
    expect(window.location.search).toContain("raio=1000");
  });

  it("trocar o raio recarrega e põe o raio no endereço; ordenar os concorrentes", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681&raio=500");
    mocks.getSchoolMercado.mockImplementation((_i, r) => Promise.resolve(M(r)));
    render(MercadoPage);
    await screen.findByTestId("texto-demanda");
    expect(mocks.getSchoolMercado).toHaveBeenCalledWith("35004681", 500);
    await fireEvent.click(screen.getByTestId("raio-2000"));
    await waitFor(() => expect(window.location.search).toContain("raio=2000"));
    // número: o primeiro clique ordena do maior para o menor; o segundo inverte
    await fireEvent.click(screen.getByRole("button", { name: /^Total/ }));
    expect(screen.getAllByTestId("concorrente").map((r) => r.querySelector("a").textContent)).toEqual(["ESCOLA B", "COLEGIO A"]);
    await fireEvent.click(screen.getByRole("button", { name: /^Total/ }));
    expect(screen.getAllByTestId("concorrente").map((r) => r.querySelector("a").textContent)).toEqual(["COLEGIO A", "ESCOLA B"]);
  });

  it("escola sem coordenada e erro", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=1");
    mocks.getSchoolMercado.mockResolvedValue({ erro: "sem_coordenada", escola: { escola: "X", co_municipio: "3550308", municipio: "São Paulo" } });
    const { unmount } = render(MercadoPage);
    const aviso = await screen.findByTestId("sem-coordenada");
    expect(aviso).toHaveTextContent("Esta escola não tem coordenada no Censo Escolar");
    // #1088 (MV-02): o atalho para marcar no mapa onde a escola fica
    expect(aviso).toHaveTextContent("marcar no mapa de São Paulo onde a escola fica");
    expect(screen.getByTestId("link-marcar-escola")).toHaveAttribute("href", "/mercado?ibge=3550308&inep=1&raio=1000");
    unmount();
    mocks.getSchoolMercado.mockRejectedValue(new ApiError("Escola não encontrada no Censo Escolar", { status: 404 }));
    render(MercadoPage);
    expect(await screen.findByRole("alert")).toHaveTextContent("Escola não encontrada");
  });

  it("as unidades da mesma mantenedora à parte (#636)", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004897");
    mocks.getSchoolMercado.mockResolvedValue({ ...M(), mesma_mantenedora: [
      { cod_inep: "35288020", escola: "EMILIO RIBAS DE ENSINO FUNDAMENTAL COLEGIO", distancia_m: 1854, total: 484, conveniada: false } ] });
    render(MercadoPage);
    expect(await screen.findByTestId("texto-concorrentes")).toHaveTextContent(
      "2 escolas privadas concorrentes num raio de 1 km (153 matrículas); 1 conveniada com o poder público. 1 escola da mesma mantenedora fica à parte (pelo CNPJ declarado ao Censo).");
    expect(screen.getByTestId("mesma-mantenedora")).toHaveTextContent("EMILIO RIBAS DE ENSINO FUNDAMENTAL COLEGIO · 1.854 m · 484 matrículas");
    expect(screen.getAllByTestId("concorrente")).toHaveLength(2);
    // #909 (PV-01): o CNPJ fictício não liga unidades, e a nota diz isso
    expect(screen.getByTestId("mesma-mantenedora")).toHaveTextContent(/CNPJ não informado ou inválido \(o Censo traz 99999999999999/);
  });

  it("os índices contra esta escola, ordenáveis, e as outras modalidades (#637)", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004897");
    const base = M();
    base.indices_escola = { infraestrutura: 7.94, capacitacao_docente: 3.75, capacidade_gestora: 3.89, capacidade_atendimento: 4.19 };
    base.indices_versao = "indices-v7";
    base.concorrentes[0] = { ...base.concorrentes[0], outras: 5, indices: { infraestrutura: 7.67, capacitacao_docente: 4.71, capacidade_gestora: 3.9, capacidade_atendimento: 6.3 } };
    base.concorrentes[1] = { ...base.concorrentes[1], outras: 0, indices: null };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    expect(screen.getByRole("button", { name: /Outras modalidades/ })).toBeInTheDocument();
    await fireEvent.click(screen.getByTestId("vista-indices"));
    expect(screen.getByTestId("referencia")).toHaveTextContent("Esta escola");
    expect(screen.getByTestId("referencia")).toHaveTextContent("7,9");
    const colegio = screen.getAllByTestId("concorrente").find((r) => r.textContent.includes("COLEGIO A"));
    expect(colegio.querySelectorAll('[data-testid="idx-infraestrutura"]')[0]).toHaveTextContent("7,7 ▼");
    expect(colegio.querySelectorAll('[data-testid="idx-capacitacao_docente"]')[0]).toHaveTextContent("4,7 ▲");
    expect(colegio.querySelectorAll('[data-testid="idx-capacidade_gestora"]')[0]).toHaveTextContent("3,9 =");
    const semIndice = screen.getAllByTestId("concorrente").find((r) => r.textContent.includes("ESCOLA B"));
    expect(semIndice.querySelectorAll('[data-testid="idx-infraestrutura"]')[0]).toHaveTextContent("—");
    expect(screen.getByTestId("nota-indices")).toHaveTextContent("Índices do EduMaps (indices-v7)");
    // ordena pelo atendimento: o maior primeiro (sem índice por último)
    await fireEvent.click(screen.getByRole("button", { name: /^Atendimento/ }));
    expect(screen.getAllByTestId("concorrente")[0]).toHaveTextContent("COLEGIO A");
  });

  it("#773: a evolução das matrículas dos concorrentes, sem +100% para escola nova", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    const base = M();
    base.edicoes_serie = [2023, 2024, 2025];
    base.concorrentes[0] = { ...base.concorrentes[0],
      matriculas_serie: [{ ano: 2023, total: 1232 }, { ano: 2024, total: 1295 }, { ano: 2025, total: 1431 }],
      variacao: { de: 2023, ate: 2025, n: 199, pct: 16.2 } };
    base.concorrentes[1] = { ...base.concorrentes[1],
      matriculas_serie: [{ ano: 2023, total: null }, { ano: 2024, total: 90 }, { ano: 2025, total: 132 }],
      variacao: null, variacao_motivo: "sem_edicao_anterior" };
    base.concorrentes.push({ cod_inep: "3", escola: "CRECHE C", conveniada: false, distancia_m: 900, creche: 70, pre_escola: 0, anos_iniciais: 0,
      anos_finais: 0, medio: 0, total: 70, matriculas_serie: [{ ano: 2023, total: 14 }, { ano: 2024, total: 93 }, { ano: 2025, total: 70 }],
      variacao: { de: 2023, ate: 2025, n: 56, pct: null, base_pequena: true } });
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    const linha = (nome) => screen.getAllByTestId("concorrente").find((r) => r.textContent.includes(nome));
    expect(linha("COLEGIO A")).toHaveTextContent("1.2321.2951.431");
    expect(linha("COLEGIO A").querySelector('[data-testid="variacao"]')).toHaveTextContent("▲ +199 aluno(s) (+16,2%)");
    expect(linha("ESCOLA B").querySelector('[data-testid="variacao"]')).toHaveTextContent("sem a edição anterior");
    expect(linha("ESCOLA B")).toHaveTextContent("—");
    expect(linha("CRECHE C").querySelector('[data-testid="variacao"]')).toHaveTextContent(/^▲ \+56 aluno\(s\)$/);
    expect(screen.getByTestId("nota-evolucao")).toHaveTextContent("edições 2023, 2024, 2025");
    // ordena pela variação: o maior ganho primeiro, sem a edição anterior por último
    await fireEvent.click(screen.getByRole("button", { name: /^Variação/ }));
    const ordem = screen.getAllByTestId("concorrente").map((r) => r.textContent);
    expect(ordem[0]).toContain("COLEGIO A");
  });

  it("#781: o total do mercado privado do raio, com entradas e saídas", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    const base = M();
    base.edicoes_serie = [2023, 2024, 2025];
    base.mesma_mantenedora = [{ cod_inep: "9", escola: "IRMA", distancia_m: 700, total: 300 }];
    base.totais_serie = {
      concorrentes: { serie: [{ ano: 2023, total: 6000 }, { ano: 2024, total: 6200 }, { ano: 2025, total: 6300 }],
                      variacao: { de: 2023, ate: 2025, n: 300, pct: 5 } },
      mercado: { serie: [{ ano: 2023, total: 6523 }, { ano: 2024, total: 6779 }, { ano: 2025, total: 6883 }],
                 variacao: { de: 2023, ate: 2025, n: 360, pct: 5.5 } },
      entraram: 2, fecharam: { escolas: 1, matriculas: 120 },
    };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    expect(screen.queryByTestId("texto-totais-serie")).not.toBeInTheDocument();
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    expect(screen.getByTestId("texto-totais-serie")).toHaveTextContent(
      "O mercado privado do raio cresceu 5,5% (360 alunos) de 2023 a 2025; os concorrentes, +5% (+300 alunos). "
      + "2 escolas entraram no período (sem matrículas em 2023); 1 escola parou ou fechou (120 alunos em 2023, fora da soma).");
    expect(screen.getByTestId("total-concorrentes")).toHaveTextContent("6.0006.2006.300");
    expect(screen.getByTestId("total-mercado")).toHaveTextContent("6.5236.7796.883▲ +360 aluno(s) (+5,5%)");
  });

  it("#791: as públicas do raio por edição e por rede, com a frase e o aviso", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35005466");
    const base = M();
    base.edicoes_serie = [2023, 2024, 2025];
    const priv = { serie: [{ ano: 2023, total: 16427 }, { ano: 2024, total: 16832 }, { ano: 2025, total: 17247 }],
                   variacao: { de: 2023, ate: 2025, n: 820, pct: 5 } };
    base.totais_serie = { concorrentes: priv, mercado: priv, entraram: 0, fecharam: { escolas: 0, matriculas: 0 },
      publicas: { serie: [{ ano: 2023, total: 4495 }, { ano: 2024, total: 4722 }, { ano: 2025, total: 4164 }],
        variacao: { de: 2023, ate: 2025, n: -331, pct: -7.4 }, fecharam: { escolas: 1, matriculas: 37 },
        redes: [
          { rede: "municipal", serie: [{ ano: 2023, total: 2175 }, { ano: 2024, total: 2142 }, { ano: 2025, total: 2164 }], variacao: { de: 2023, ate: 2025, n: -11, pct: -0.5 } },
          { rede: "estadual", serie: [{ ano: 2023, total: 2320 }, { ano: 2024, total: 2580 }, { ano: 2025, total: 2000 }], variacao: { de: 2023, ate: 2025, n: -320, pct: -13.8 } },
        ] } };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    expect(screen.getByTestId("texto-publicas-serie")).toHaveTextContent(
      "No mesmo período, as públicas do raio perderam 331 alunos (−7,4%) e o mercado privado ganhou 820 alunos (+5%). "
      + "Por rede: rede municipal, perdeu 11 alunos (−0,5%); rede estadual, perdeu 320 alunos (−13,8%). "
      + "1 pública parou ou fechou (37 alunos em 2023, fora da soma).");
    expect(screen.getByTestId("publicas-total")).toHaveTextContent("Públicas do raio—4.4954.7224.164");
    expect(screen.getByTestId("publicas-estadual")).toHaveTextContent("Rede estadual—2.3202.5802.000");
    expect(screen.getByTestId("nota-publicas")).toHaveTextContent("não segue o aluno");
  });

  it("#791: sem pública no raio, diz isso e não mostra as linhas", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35005466");
    const base = M();
    base.edicoes_serie = [2023, 2024, 2025];
    const l = { serie: [{ ano: 2023, total: 100 }, { ano: 2025, total: 90 }], variacao: { de: 2023, ate: 2025, n: -10, pct: -10 } };
    base.totais_serie = { concorrentes: l, mercado: l, entraram: 0, fecharam: { escolas: 0, matriculas: 0 },
      publicas: { serie: [], variacao: null, redes: [], fecharam: { escolas: 0, matriculas: 0 } } };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    expect(screen.getByTestId("texto-publicas-serie")).toHaveTextContent("Nenhuma escola pública em funcionamento no raio.");
    expect(screen.queryByTestId("publicas-total")).not.toBeInTheDocument();
    expect(screen.queryByTestId("nota-publicas")).not.toBeInTheDocument();
  });

  it("#781: sem a mesma mantenedora, uma linha só; base pequena sem %", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    const base = M();
    base.edicoes_serie = [2023, 2024, 2025];
    const linha = { serie: [{ ano: 2023, total: 20 }, { ano: 2024, total: 15 }, { ano: 2025, total: 12 }],
                    variacao: { de: 2023, ate: 2025, n: -8, pct: null, base_pequena: true } };
    base.totais_serie = { concorrentes: linha, mercado: linha, entraram: 0, fecharam: { escolas: 0, matriculas: 0 } };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    expect(screen.getByTestId("texto-totais-serie")).toHaveTextContent(
      "O mercado privado do raio encolheu 8 alunos de 2023 a 2025. Nenhuma escola entrou nem fechou no período.");
    expect(screen.queryByTestId("total-mercado")).not.toBeInTheDocument();
    expect(screen.getByTestId("total-concorrentes")).toHaveTextContent("▼ −8 aluno(s)");
  });

  it("#773: sem a série, sem a vista", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    mocks.getSchoolMercado.mockResolvedValue(M());
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    expect(screen.queryByTestId("vista-evolucao")).not.toBeInTheDocument();
  });

  it("o link para explorar outro ponto a partir da escola (#634)", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681&raio=2000");
    mocks.getSchoolMercado.mockImplementation((_i, r) => Promise.resolve(M(r)));
    render(MercadoPage);
    expect(await screen.findByTestId("link-explorar")).toHaveAttribute("href", "/mercado?lat=-22.90000&lon=-45.40000&raio=2000");
  });
  it("#807: a geração da pré-escola da cidade, com as edições que já nasceram", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    mocks.getSchoolMercado.mockResolvedValue({ ...M(), geracao: {
      municipio: { codigo_ibge: 3538006, nome: "Pindamonhangaba" }, etapa: "pre_escola", fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.",
      anos: [{ ano: 2023, total: 3000 }, { ano: 2024, total: 2900 }, { ano: 2025, total: 2800 }], variacao: { de: 2023, ate: 2025, n: -200, pct: -6.7 },
      proximas: [{ ano: 2026, total: 2700 }, { ano: 2027, total: 2600, preliminar: true }], variacao_proximas: { de: 2025, ate: 2027, n: -200, pct: -7.1 } } });
    render(MercadoPage);
    expect(await screen.findByTestId("texto-geracao")).toHaveTextContent("nascidas em Pindamonhangaba: 3.000 na edição de 2023 e 2.800 na de 2025 (-6,7%)");
    expect(screen.getByTestId("texto-geracao-proximas")).toHaveTextContent("de 2027 já nasceram: 2.600 em Pindamonhangaba, -7,1% sobre as 2.800 da edição de 2025");
    expect(screen.getByTestId("geracao-ano-2027")).toHaveTextContent("2.600");
    expect(screen.getByTestId("nota-geracao")).toHaveTextContent("É o município inteiro, não o raio.");
  });

  it("#807: sem a geração, sem o bloco", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35004681");
    mocks.getSchoolMercado.mockResolvedValue(M());
    render(MercadoPage);
    await screen.findByTestId("texto-demanda");
    expect(screen.queryByTestId("mercado-geracao")).toBeNull();
  });

  it("#800: o quadro por etapa e o seletor que troca a tabela e as frases", async () => {
    window.history.replaceState({}, "", "/escola/mercado?inep=35005466");
    const base = M(2000);
    base.edicoes_serie = [2023, 2024, 2025];
    base.concorrentes = [concorrenteEtapas];
    base.totais_serie = { concorrentes: MERCADO, mercado: MERCADO, entraram: 0,
      fecharam: { escolas: 0, matriculas: 0, etapas: {} }, publicas: PUBLICAS };
    mocks.getSchoolMercado.mockResolvedValue(base);
    render(MercadoPage);
    await screen.findByTestId("texto-concorrentes");
    await fireEvent.click(screen.getByTestId("vista-evolucao"));
    expect(screen.getByTestId("texto-etapas-serie")).toHaveTextContent("mas a pré-escola privada encolheu 13,8% (156 alunos)");
    expect(screen.getByTestId("etapa-pre_escola")).toHaveTextContent("Pré-escola1.134978▼ −156 aluno(s) (-13,8%)495 520 ▲ +25 aluno(s) (+5,1%)779 (0 a 4 anos)");
    expect(screen.getByTestId("etapa-serie-total")).toHaveAttribute("aria-pressed", "true");
    await fireEvent.click(screen.getByTestId("etapa-serie-medio"));
    expect(screen.getByTestId("texto-totais-serie")).toHaveTextContent(/^No ensino médio, o mercado privado do raio cresceu 8,3%/);
    expect(screen.getByTestId("texto-publicas-serie")).toHaveTextContent(/^No ensino médio, no mesmo período, as públicas do raio perderam 151 alunos/);
    expect(screen.getByTestId("total-concorrentes")).toHaveTextContent("4.3084.6334.666▲ +358 aluno(s) (+8,3%)");
    expect(screen.getByTestId("variacao")).toHaveTextContent("▲ +20 aluno(s) (+20%)");
    await fireEvent.click(screen.getByTestId("etapa-serie-creche"));
    expect(screen.getByTestId("variacao")).toHaveTextContent("—");
    expect(screen.getByTestId("nota-evolucao")).toHaveTextContent("a faixa de idade é do Censo 2022");
  });
});

