// src/features/comparar-redes/pages/CompararRedesPage.test.js
// #648 (QG-04 da P5): as redes municipais da UF lado a lado.
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";

const mocks = vi.hoisted(() => ({ getCompararRedes: vi.fn(), getPddeRetido: vi.fn() }));
vi.mock("../api/compararRedesApi.js", () => ({ getCompararRedes: mocks.getCompararRedes, getPddeRetido: mocks.getPddeRetido }));
vi.mock("@/features/fontes/components/FonteDado.svelte", async () => ({
  default: (await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")).default,
}));

import CompararRedesPage from "./CompararRedesPage.svelte";

// #1013: as seções de baixo começam recolhidas
const abrir = async (titulo) => fireEvent.click(await screen.findByRole("button", { name: titulo }));

const rede = (o) => ({ meses: 12, meses_incompletos: [], porte: "100_500mil", comparavel_ano_anterior: true, abaixo_piso: 1,
  ideb: { anos_iniciais: { ideb: 6 }, anos_finais: null }, fundeb_parte_70: 70, ...o });
const DADOS = {
  uf: "MT", ano: 2025, anos: [2026, 2025], porte: null, ano_censo: 2025, ideb_edicao: { anos_iniciais: 2023, anos_finais: 2023 },
  cobertura: { redes_municipais: 142, com_folha: 3, ano_completo: 1, matriculas: 455769, matriculas_com_folha: 92020 },
  redes: [
    rede({ codigo_ibge: "5103403", municipio: "Cuiabá", porte: "mais_500mil", matriculas: 59411, folha_por_aluno: 8239, fundeb_parte_70: 77.8,
      meses_incompletos: [9, 10], ideb: { anos_iniciais: { ideb: 5.8 }, anos_finais: { ideb: 4.9 } } }),
    rede({ codigo_ibge: "5107909", municipio: "Sinop", matriculas: 23195, folha_por_aluno: 8204, ideb: { anos_iniciais: { ideb: 6.2 } } }),
    rede({ codigo_ibge: "5107602", municipio: "Rondonópolis", matriculas: 29614, folha_por_aluno: 5427, meses: 5, fundeb_parte_70: null,
      abaixo_piso: 249, ideb: { anos_iniciais: { ideb: 5.5 } } }),
  ],
  sem_folha: [{ codigo_ibge: "5105259", municipio: "Lucas do Rio Verde", matriculas: 14249 }],
};
// #723: o repasse federal (todas as redes) e a marca na tabela da folha
const DADOS_REPASSE = {
  ...DADOS,
  redes: DADOS.redes.map((r) => ({ ...r, amazonia_legal: true })),
  repasse: { ano: 2025, anos: [2025], ano_censo: 2025, amazonia_legal_edicao: 2024, fonte: "CGU", medianas_porte: {},
    redes: [{ codigo_ibge: "5105259", municipio: "Lucas do Rio Verde", porte: "50_100mil", matriculas: 14249, amazonia_legal: true,
      repasse_total: 1e7, repasse_por_aluno: 702, repasse_vs_mediana_porte: 3.5, complementacao_fundeb_por_aluno: 0, folha_por_aluno: null }] },
};

describe("CompararRedesPage (#648)", () => {
  beforeEach(() => vi.clearAllMocks());
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("sem UF, pede a UF e não busca", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes");
    render(CompararRedesPage);
    expect(await screen.findByTestId("escolha-uf")).toBeInTheDocument();
    expect(mocks.getCompararRedes).not.toHaveBeenCalled();
  });

  it("abre a UF do endereço com a cobertura, o resumo, o gráfico e a tabela", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue(DADOS);
    render(CompararRedesPage);
    expect(await screen.findByTestId("cobertura")).toHaveTextContent(
      "3 de 142 redes municipais de MT têm a folha de 2025 na base (92.020 de 455.769 matrículas municipais). As demais não estão na base: não foram carregadas ou não têm a planilha no SIOPE.");
    expect(mocks.getCompararRedes).toHaveBeenCalledWith({ uf: "MT", ano: 2025, porte: null });
    expect(screen.getByTestId("resumo")).toHaveTextContent("de R$ 5.427 (Rondonópolis) a R$ 8.239 (Cuiabá)");
    expect(screen.getAllByTestId("ponto-rede")).toHaveLength(3);
    const linhas = screen.getAllByTestId("linha-rede");
    expect(linhas.map((l) => l.querySelector("a").textContent)).toEqual(["Cuiabá", "Sinop", "Rondonópolis"]);
    expect(within(linhas[0]).getByRole("link")).toHaveAttribute("href", "/municipio/financeiro?codigo_ibge=5103403&ano=2025");
    expect(linhas[0]).toHaveTextContent("estimados no mês típico: set, out");
    expect(linhas[2]).toHaveTextContent("5 de 12 meses por escola; sem DCA do Fundeb no ano");
    expect(linhas[0]).toHaveTextContent("77,8%");
    expect(screen.getByTestId("sem-folha")).toHaveTextContent("Lucas do Rio Verde (14.249)");
    expect(window.location.search).toBe("?uf=MT&ano=2025");
    // #825: o link para o mapa da UF
    expect(screen.getByTestId("link-mapa-uf")).toHaveAttribute("href", "/uf/mapa?uf=MT");
  });

  it("#790: a variação das matrículas na tabela e o bloco das matrículas das redes", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    const { MAT } = await import("../utils/matriculasRedes.fixture.js");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, matriculas: MAT,
      redes: DADOS.redes.map((r, i) => ({ ...r, variacao_matriculas: i === 0 ? { de: 2023, ate: 2025, n: -900, pct: -1.5 } : null })) });
    render(CompararRedesPage);
    const linhas = await screen.findAllByTestId("linha-rede");
    expect(within(linhas[0]).getByTestId("var-matriculas")).toHaveTextContent("-1,5%");
    expect(within(linhas[1]).getByTestId("var-matriculas")).toHaveTextContent("—");
    await abrir("As matrículas das redes");
    expect(screen.getByTestId("matriculas-redes-resumo")).toHaveTextContent("2 de 4 redes municipais perderam alunos");
  });

  it("ordena pela coluna clicada", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT");
    mocks.getCompararRedes.mockResolvedValue(DADOS);
    render(CompararRedesPage);
    await screen.findByTestId("tabela-redes");
    await fireEvent.click(screen.getByRole("button", { name: /IDEB anos iniciais/ }));
    expect(screen.getAllByTestId("linha-rede").map((l) => l.querySelector("a").textContent)).toEqual(["Sinop", "Cuiabá", "Rondonópolis"]);
    await fireEvent.click(screen.getByRole("button", { name: /IDEB anos iniciais/ }));
    expect(screen.getAllByTestId("linha-rede").map((l) => l.querySelector("a").textContent)).toEqual(["Rondonópolis", "Cuiabá", "Sinop"]);
  });

  it("o porte e a etapa mudam a busca e o endereço", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue(DADOS);
    render(CompararRedesPage);
    await screen.findByTestId("tabela-redes");
    await fireEvent.change(screen.getByTestId("filtro-porte"), { target: { value: "100_500mil" } });
    await waitFor(() => expect(mocks.getCompararRedes).toHaveBeenLastCalledWith({ uf: "MT", ano: 2025, porte: "100_500mil" }));
    await fireEvent.change(screen.getByTestId("filtro-etapa"), { target: { value: "anos_finais" } });
    await waitFor(() => expect(window.location.search).toBe("?uf=MT&ano=2025&porte=100_500mil&etapa=anos_finais"));
    expect(mocks.getCompararRedes).toHaveBeenCalledTimes(2);
  });

  it("#650: a declaração parcial provável no gráfico, na tabela e na nota", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf", n: 141 };
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS,
      criterio_parcial: { mediana: 12.6, limite: 31.4, base: "uf", n: 141 },
      redes: [...DADOS.redes, rede({ codigo_ibge: "5107701", municipio: "Rosário Oeste", matriculas: 1637, folha_por_aluno: 1611,
        fundeb_parte_70: 16.6, fundeb_nota: "abaixo_50", declaracao_parcial: p, ideb: { anos_iniciais: { ideb: 4.7 } } })] });
    render(CompararRedesPage);
    expect(await screen.findByTestId("resumo")).toHaveTextContent("de R$ 5.427 (Rondonópolis) a R$ 8.239 (Cuiabá)");
    expect(screen.getByTestId("resumo")).toHaveTextContent("Rosário Oeste fica fora da faixa: declaração parcial provável");
    expect(screen.getAllByTestId("ponto-parcial")).toHaveLength(1);
    expect(screen.getByTestId("legenda-parcial")).toBeInTheDocument();
    const linha = screen.getAllByTestId("linha-rede").find((l) => l.textContent.includes("Rosário Oeste"));
    expect(linha).toHaveTextContent("declaração parcial provável: 109,1 alunos por profissional do magistério");
    expect(linha).toHaveTextContent("Fundeb na folha abaixo de 50%");
    expect(screen.getByTestId("nota-parcial")).toHaveTextContent("31,4 alunos por profissional do magistério pago no ano (2,5 vezes a mediana das 141 redes de MT com folha, 12,6)");
  });

  it("#651: a busca filtra a tabela, e o destaque marca a rede no gráfico e na tabela", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025&destaque=5107602");
    const d = { ...DADOS, redes: DADOS.redes.map((r) => r.codigo_ibge === "5107602"
      ? { ...r, vs_mediana_porte: -24.3, mediana_porte: 7166, redes_porte: 5 } : r) };
    mocks.getCompararRedes.mockResolvedValue(d);
    render(CompararRedesPage);
    expect(await screen.findByTestId("texto-destaque")).toHaveTextContent(
      "Rondonópolis: R$ 5.427 por aluno, −24,3% da mediana das 5 redes do porte (R$ 7.166).");
    expect(screen.getByTestId("ponto-destaque")).toBeInTheDocument();
    const linha = screen.getAllByTestId("linha-rede").find((l) => l.dataset.ibge === "5107602");
    expect(linha.className).toContain("bg-amber-50");
    expect(linha).toHaveTextContent("−24,3%");
    expect(window.location.search).toBe("?uf=MT&ano=2025&destaque=5107602");
    await fireEvent.input(screen.getByTestId("busca-rede"), { target: { value: "cuiaba" } });
    expect(screen.getAllByTestId("linha-rede").map((l) => l.querySelector("a").textContent)).toEqual(["Cuiabá"]);
    await fireEvent.click(screen.getByRole("button", { name: "tirar o destaque" }));
    expect(screen.queryByTestId("texto-destaque")).toBeNull();
    expect(window.location.search).toBe("?uf=MT&ano=2025");
  });

  it("#654: o quadro de quem gasta mais e entrega menos, o filtro e a etapa", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    const d = { ...DADOS, criterio_gasta: { min_redes: 5, portes: {} },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, vs_mediana_porte: 12.5, ideb_vs_mediana_porte: { anos_iniciais: -0.8, anos_finais: null },
            gasta_mais_entrega_menos: { anos_iniciais: true, anos_finais: false } }
        : { ...r, gasta_mais_entrega_menos: { anos_iniciais: false, anos_finais: false } }) };
    mocks.getCompararRedes.mockResolvedValue(d);
    render(CompararRedesPage);
    const lista = await screen.findByTestId("lista-gasta");
    // #1013: uma linha por rede, que abre para o detalhe
    expect(lista).toHaveTextContent("Sinop (100 a 500 mil hab.) folha por aluno R$ 8.204 (+12,5%), IDEB 6,2 (−0,8); resiste a");
    // #663: sem a marca da declarada nem meses estimados na fixture
    expect(screen.getByTestId("dependencia")).toHaveTextContent("só com a estimada (0 meses estimados)");
    expect(screen.getByTestId("criterio-gasta")).toHaveTextContent("acima do 3º quartil das redes do mesmo porte na UF e IDEB dos anos iniciais abaixo do 1º quartil");
    expect(screen.getAllByTestId("ponto-marcado")).toHaveLength(1);
    await fireEvent.click(screen.getByTestId("so-marcadas"));
    expect(screen.getAllByTestId("linha-rede").map((l) => l.querySelector("a").textContent)).toEqual(["Sinop"]);
    await fireEvent.change(screen.getByTestId("filtro-etapa"), { target: { value: "anos_finais" } });
    expect(await screen.findByTestId("nenhuma-gasta")).toHaveTextContent("Nenhuma rede cumpre o critério nos anos finais.");
  });

  it("#668: as redes que a estimativa das outras tira do quadro, à parte, com o corte nas duas folhas", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    const d = { ...DADOS, criterio_gasta: { min_redes: 5, portes: { "100_500mil": { folha: { p75: 9714 }, folha_declarada: { p75: 9406 } } } },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, folha_por_aluno: 9442, folha_por_aluno_declarada: 9442, ideb_vs_mediana_porte: { anos_iniciais: -1.1 },
            gasta_mais_entrega_menos: { anos_iniciais: false }, gasta_mais_entrega_menos_declarada: { anos_iniciais: true } }
        : { ...r, gasta_mais_entrega_menos: { anos_iniciais: false } }) };
    mocks.getCompararRedes.mockResolvedValue(d);
    render(CompararRedesPage);
    const ex = await screen.findByTestId("lista-excluidas");
    expect(ex).toHaveTextContent("Sinop (100 a 500 mil hab.): IDEB 6,2 (−1,1 da mediana do porte)");
    expect(screen.getByTestId("excluida-texto")).toHaveTextContent(
      "folha por aluno R$ 9.442, acima do corte do porte com a declarada (R$ 9.406) e abaixo com a estimada (R$ 9.714): o corte subiu com a estimativa das outras redes do porte");
    expect(screen.getByTestId("nenhuma-gasta")).toHaveTextContent("Nenhuma rede cumpre o critério nos anos iniciais com a folha estimada.");
    const sinop = screen.getAllByTestId("linha-rede").find((l) => l.querySelector("a").textContent === "Sinop");
    expect(sinop).toHaveTextContent("sairia do quadro só pela estimativa das outras redes do porte");
    await fireEvent.click(screen.getByTestId("so-marcadas"));
    expect(screen.getAllByTestId("linha-rede").map((l) => l.querySelector("a").textContent)).toEqual(["Sinop"]);
  });

  it("#671: os cortes de cada porte no quadro, com a regra", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, criterio_gasta: { min_redes: 5, portes: {
      "100_500mil": { folha: { n: 5, p75: 7980 }, folha_declarada: { n: 5, p75: 7980 }, ideb: { anos_iniciais: { n: 5, p25: 5.5 } } },
      mais_500mil: { folha: { n: 1, p75: 8885 }, folha_declarada: { n: 1, p75: 8239 }, ideb: { anos_iniciais: { n: 1, p25: 5.8 } } } } } });
    render(CompararRedesPage);
    const linhas = await screen.findAllByTestId("corte-porte");
    expect(linhas[0]).toHaveTextContent("100 a 500 mil hab.5 · 5R$ 7.980 · R$ 7.980 5,5");
    expect(linhas[1]).toHaveTextContent("Mais de 500 mil hab.1 · 1não avaliado (menos de 5 redes)");
    expect(screen.getByTestId("regra-cortes")).toHaveTextContent("interpolação linear");
    // #672: o alcance, com o porte não avaliado pelo nome
    expect(screen.getByTestId("alcance-frase")).toHaveTextContent("Avaliadas nos anos iniciais: 2 de 3 redes com folha (47% das matrículas");
    expect(screen.getByTestId("fora-porte")).toHaveTextContent("porte com menos de 5 redes: 1 rede (53% das matrículas): Cuiabá");
  });

  it("#677: o INSE na tabela e a frase das marcadas no quadro", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, criterio_inse: { n: 3, p25: 4.9, med: 5.1 }, criterio_gasta: { min_redes: 5, portes: {} },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, inse: { media: 4.82, escolas_com: 6, escolas: 15, baixo: true }, vs_mediana_porte: 10, gasta_mais_entrega_menos: { anos_iniciais: true } }
        : { ...r, inse: { media: 5.3, escolas_com: 2, escolas: 4, baixo: false } }) });
    render(CompararRedesPage);
    expect(await screen.findByTestId("inse-marcadas")).toHaveTextContent("1 das 1 redes marcadas está no 1º quartil do nível socioeconômico (INSE) das redes da UF (até 4,9; mediana 5,1)");
    expect(screen.getByTestId("inse-quadro")).toHaveTextContent("INSE 4,82, no 1º quartil da UF (até 4,9) (INSE de 6 de 15 escolas)");
    // #692: o link para o contexto do IDEB da rede marcada
    expect(screen.getByTestId("link-contexto-ideb").getAttribute("href")).toBe("/municipio/contexto-ideb?codigo_ibge=5107909");
    expect(screen.getAllByTestId("inse-rede").map((c) => c.textContent)).toContain("4,82 · 6 de 15▾");
  });

  it("#683: o número de escolas do IDEB no quadro e na tabela", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, criterio_gasta: { min_redes: 5, portes: {} },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, ideb: { anos_iniciais: { ideb: 6.2, escolas: 1 } }, vs_mediana_porte: 10, gasta_mais_entrega_menos: { anos_iniciais: true } }
        : { ...r, ideb: { anos_iniciais: { ideb: r.ideb?.anos_iniciais?.ideb ?? 5, escolas: 4 } } }) });
    render(CompararRedesPage);
    expect(await screen.findByTestId("ideb-uma-escola")).toHaveTextContent("A rede marcada tem o IDEB dos anos iniciais de uma escola só.");
    expect(screen.getByTestId("ideb-escolas")).toHaveTextContent("IDEB de uma escola: varia muito de uma edição para outra");
    const celulas = screen.getAllByTestId("ideb-ai").map((c) => c.textContent);
    expect(celulas).toContain("6,2 · 1 esc.");
    expect(celulas).toContain("5,8 · 4 esc.");
  });

  it("#684: a persistência da entrega menor no quadro e no método", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, criterio_gasta: { min_redes: 5, portes: {} },
      criterio_persistencia: { edicoes: { anos_iniciais: [2017, 2019, 2021] }, min_edicoes: 2, min_redes: 5 },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, vs_mediana_porte: 10, gasta_mais_entrega_menos: { anos_iniciais: true }, entrega_persistente: { anos_iniciais: true },
            ideb_anteriores: { anos_iniciais: [{ ano: 2017, ideb: 5.0, p25: 5.5, n: 6, abaixo: true }, { ano: 2019, ideb: 5.1, p25: 5.6, n: 6, abaixo: true }, { ano: 2021, ideb: null, p25: 5.2, n: 6, abaixo: null }] } }
        : r) });
    render(CompararRedesPage);
    expect(await screen.findByTestId("persistencia")).toHaveTextContent("Edições anteriores do IDEB: abaixo do 1º quartil do porte em 2017 e 2019; sem nota em 2021. Entrega menor persistente.");
    expect(screen.getByTestId("resumo-quadro")).toHaveTextContent("resiste a 1 de 1 leitura de sensibilidade.");
    // #687: a tabela das leituras
    const linha = screen.getByTestId("leituras-linha");
    expect(linha).toHaveTextContent("Sinop");
    expect(linha).toHaveTextContent("sem leitura");
    expect(linha).toHaveTextContent("1 de 1");
    expect(screen.getByTestId("regra-leituras")).toHaveTextContent("Nenhuma leitura muda a seleção");
    expect(screen.getByTestId("regra-persistencia")).toHaveTextContent("2021 foi o ano da pandemia");
  });

  it("#679: a dependência com INSE parecido e as que só entrariam nela", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, criterio_inse: { n: 3, p25: 4.9, med: 5.1 }, criterio_inse_parecido: { mediana: 5.1, min_redes: 5 },
      criterio_gasta: { min_redes: 5, portes: {} },
      redes: DADOS.redes.map((r) => r.codigo_ibge === "5107909"
        ? { ...r, gasta_mais_entrega_menos: { anos_iniciais: true }, gasta_mais_entrega_menos_inse: { anos_iniciais: false } }
        : r.codigo_ibge === "5103403"
          ? { ...r, gasta_mais_entrega_menos: { anos_iniciais: false }, gasta_mais_entrega_menos_inse: { anos_iniciais: true } }
          : { ...r, gasta_mais_entrega_menos: { anos_iniciais: false } }) });
    render(CompararRedesPage);
    expect(await screen.findByTestId("dependencia")).toHaveTextContent("não entre as de INSE parecido");
    expect(screen.getByTestId("lista-so-inse")).toHaveTextContent("Cuiabá");
    expect(screen.getByTestId("regra-inse-parecido")).toHaveTextContent("a seleção acima não muda");
    // #681: o resumo antes do método, que fica em "Como a seleção foi feita"
    const resumo = screen.getByTestId("resumo-quadro");
    expect(resumo).toHaveTextContent("1 rede marcada");
    const como = screen.getByTestId("como-selecao");
    expect(resumo.compareDocumentPosition(como) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(within(como).getByTestId("criterio-gasta")).toBeInTheDocument();
    expect(resumo.compareDocumentPosition(screen.getByTestId("lista-gasta")) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
  });

  it("#658: a folha estimada, com a declarada embaixo", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, redes: DADOS.redes.map((r) => r.codigo_ibge === "5103403"
      ? { ...r, folha_por_aluno: 8885, folha_por_aluno_declarada: 8239, fundeb_parte_70: 82.8, fundeb_parte_70_declarada: 77.8, meses_estimados: [9, 10] }
      : { ...r, folha_por_aluno_declarada: r.folha_por_aluno }) });
    render(CompararRedesPage);
    await screen.findByTestId("tabela-redes");
    const cuiaba = screen.getAllByTestId("linha-rede").find((l) => l.dataset.ibge === "5103403");
    expect(cuiaba).toHaveTextContent("R$ 8.885declarada R$ 8.239");
    expect(cuiaba).toHaveTextContent("82,8%declarada 77,8%");
    expect(cuiaba).toHaveTextContent("estimados no mês típico: set, out");
    expect(screen.getAllByTestId("folha-declarada")).toHaveLength(1);
    expect(screen.getByTestId("nota-estimada")).toHaveTextContent("a mediana dos meses completos, sem dezembro");
  });

  it("sem rede com folha no recorte, diz", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=AC");
    mocks.getCompararRedes.mockResolvedValue({ ...DADOS, uf: "AC", redes: [], sem_folha: [], cobertura: { ...DADOS.cobertura, com_folha: 0 } });
    render(CompararRedesPage);
    expect(await screen.findByTestId("sem-redes")).toHaveTextContent("Nenhuma rede municipal de AC tem folha de 2025 na base.");
  });

  it("#723: a marca da Amazônia Legal na tabela da folha e o repasse de todas as redes, inclusive sem folha", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT");
    mocks.getCompararRedes.mockResolvedValue(DADOS_REPASSE);
    render(CompararRedesPage);
    const tab = await screen.findByTestId("tabela-redes");
    expect(within(tab).getAllByLabelText("Amazônia Legal")).toHaveLength(3);
    await abrir("O repasse federal por aluno");
    const rep = screen.getByRole("table", { name: /Repasse federal por aluno/ });
    expect(rep).toHaveTextContent("Lucas do Rio Verde");
    expect(rep).toHaveTextContent("R$ 702");
    expect(mocks.getCompararRedes.mock.calls[0][0]).not.toHaveProperty("anoRepasse");
  });

  it("#797: o PDDE retido carrega à parte, pela UF e pelo porte", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT");
    mocks.getCompararRedes.mockResolvedValue(DADOS);
    mocks.getPddeRetido.mockResolvedValue({ uf: "MT", exercicios: [2025], metodo: "pdde-retido-v1", aviso: "x",
      resumo: { prefeituras: 1, escolas: 2, devido: 100, pago: 0, sem_pagar: 100 }, pais: null, redes: [] });
    render(CompararRedesPage);
    await abrir("O PDDE parado nas contas das escolas");
    expect(await screen.findByTestId("retido-resumo")).toHaveTextContent("Em MT, 1 prefeitura tem 2 escolas municipais");
    expect(mocks.getPddeRetido).toHaveBeenCalledWith({ uf: "MT", porte: null, exercicio: null });
  });
});

// #1131 (TG-02): o roteiro da comparação aponta para o markup real
import { seletorDoAlvo } from "@/shared/tour/tourManager.svelte.js";
import tourComparar from "@/shared/tour/tours/compararRedes.js";

describe("tour comparar-redes × markup (#1131)", () => {
  afterEach(() => window.history.replaceState({}, "", "/"));
  it("com a UF, todos os alvos existem", async () => {
    window.history.replaceState({}, "", "/municipio/comparar-redes?uf=MT&ano=2025");
    mocks.getCompararRedes.mockResolvedValue(DADOS);
    mocks.getPddeRetido.mockResolvedValue(null);
    const { container } = render(CompararRedesPage);
    await screen.findByTestId("indice-secoes");
    const faltando = tourComparar.passos.map((p) => p.alvo).filter((a) => !container.querySelector(seletorDoAlvo(a)));
    expect(faltando).toEqual([]);
  });
});
