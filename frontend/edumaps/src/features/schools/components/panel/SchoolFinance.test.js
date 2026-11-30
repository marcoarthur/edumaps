// src/features/schools/components/panel/SchoolFinance.test.js
import { render, screen, fireEvent } from "@testing-library/svelte";
import { describe, it, expect, vi } from "vitest";
import SchoolFinance from "./SchoolFinance.svelte";
import { router } from "@/app/router.svelte.js";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (
    await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")
  ).default;
  return { LineChart: stub, DonutChart: stub };
});

vi.mock("@/app/router.svelte.js", () => ({ router: { navigate: vi.fn() } }));

const SERIES = [
  { ano: 2025, mes: "Janeiro", mes_num: 1, total_salario: 1000, total_profissionais: 10 },
  { ano: 2025, mes: "Dezembro", mes_num: 12, total_salario: 2000, total_profissionais: 12 },
];
const CATEGORIAS = [
  { categoria: "Docente licenciatura plena", total_salario: 2500, total_profissionais: 8 },
  { categoria: "Secretaria escolar", total_salario: 500, total_profissionais: 2 },
];

function setup() {
  render(SchoolFinance, {
    props: { inep: "12345678", series: SERIES, categorias: CATEGORIAS },
  });
}

describe("SchoolFinance", () => {
  it("renderiza os gráficos (custo, profissionais e categorias)", () => {
    setup();
    const stubs = document.querySelectorAll('[data-testid="carbon-chart-stub"]');
    expect(stubs.length).toBeGreaterThanOrEqual(3);
  });

  it("lista as categorias com ícones", () => {
    setup();
    expect(screen.getByText("Categorias profissionais")).toBeInTheDocument();
    expect(screen.getByText("Docentes")).toBeInTheDocument();
    expect(screen.getByText("Administrativo")).toBeInTheDocument();
    expect(screen.getAllByRole("img").length).toBeGreaterThan(0);
  });

  it("navega para a folha completa na competência mais recente", async () => {
    setup();
    const button = screen.getByRole("button", { name: /ver folha completa/i });
    await fireEvent.click(button);

    expect(router.navigate).toHaveBeenCalledWith(
      "/escola/payroll?inep=12345678&date=12-2025",
    );
  });

  it("escopa como rede municipal quando a origem é a Secretaria", () => {
    render(SchoolFinance, {
      props: {
        inep: "12345678",
        series: SERIES,
        categorias: CATEGORIAS,
        totalProfissionais: 3632,
        origem: "rede",
      },
    });

    expect(screen.getByText(/Painel da rede municipal — não desta escola/)).toBeInTheDocument();
    expect(
      screen.getByText((_, el) =>
        el?.tagName === "H2" && /Categorias profissionais/.test(el.textContent) &&
        /rede municipal/.test(el.textContent),
      ),
    ).toBeInTheDocument();
    // #585: a folha detalhada do total da Secretaria passa a existir
    expect(screen.getByRole("button", { name: /ver folha completa/i })).not.toBeDisabled();
  });
});

// #553 (QS-01 da P5): a folha do ano por fonte de recurso.
describe("SchoolFinance — por fonte de recurso (#553)", () => {
  const UBATUBA = { fundeb_70: 63980190, fundeb_30: 208437, outras: 3507782, total: 67696409, nao_informado: 0 };

  it("mostra as três partes, com o percentual e o aviso do mínimo legal", () => {
    render(SchoolFinance, { props: { inep: "35070212", series: SERIES, categorias: CATEGORIAS, porFonte: UBATUBA, ano: 2026 } });
    const card = screen.getByTestId("folha-por-fonte");
    expect(card).toHaveTextContent("Por fonte de recurso em 2026");
    expect(screen.getByTestId("fonte-fundeb_70")).toHaveTextContent("Fundeb, parcela de 70%");
    expect(screen.getByTestId("fonte-fundeb_70")).toHaveTextContent("94,5%");
    expect(screen.getByTestId("fonte-fundeb_30")).toHaveTextContent("0,3%");
    expect(screen.getByTestId("fonte-outras")).toHaveTextContent("5,2%");
    expect(screen.queryByTestId("fonte-nao_informado")).toBeNull();
    expect(screen.getByTestId("aviso-minimo-legal")).toHaveTextContent("Não é a verificação do mínimo de 70% exigido em lei");
  });

  it("no total da Secretaria, diz que é a rede municipal", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", porFonte: { ...UBATUBA } } });
    expect(screen.getByTestId("folha-por-fonte")).toHaveTextContent("rede municipal");
  });

  it("sem a divisão, o cartão não aparece", () => {
    setup();
    expect(screen.queryByTestId("folha-por-fonte")).toBeNull();
  });
});

// #557 (QT-01 da P2): mês com a folha do município pela metade.
describe("SchoolFinance — meses incompletos (#557)", () => {
  const INC = [
    { mes: 9, nome: "setembro", registros: 3269, categorias: 2, registros_habitual: 9680, categorias_habitual: 4 },
    { mes: 10, nome: "outubro", registros: 3253, categorias: 1, registros_habitual: 9680, categorias_habitual: 4 },
  ];
  it("avisa, com os números e sem afirmar a causa", () => {
    const serie = [8, 9, 10].map((m) => ({ ano: 2025, mes: String(m), mes_num: m, total_salario: 1000, total_profissionais: 10 }));
    render(SchoolFinance, { props: { inep: "51171805", series: serie, categorias: CATEGORIAS, ano: 2025, mesesIncompletos: INC } });
    const a = screen.getByTestId("aviso-meses-incompletos");
    expect(a).toHaveTextContent("Setembro e outubro de 2025 têm bem menos profissionais declarados");
    expect(a).toHaveTextContent("setembro: 3.269 registros em 2 categorias, contra 9.680 em 4 num mês típico");
    expect(a).toHaveTextContent("outubro: 3.253 registros em 1 categoria");
    expect(a).toHaveTextContent("Pode ser a declaração do município ao SIOPE ou a carga");
    expect(a).toHaveTextContent("Nesses meses");
  });
  it("mês incompleto fora da série da escola: sem aviso", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2026,
      mesesIncompletos: [{ mes: 6, nome: "junho", registros: 2439, categorias: 2, registros_habitual: 12422, categorias_habitual: 5 }] } });
    expect(screen.queryByTestId("aviso-meses-incompletos")).toBeNull();
  });

  it("sem mês incompleto, sem aviso", () => {
    setup();
    expect(screen.queryByTestId("aviso-meses-incompletos")).toBeNull();
  });
});

// #558 (QT-02 da P2): meses em que o município declarou só o total da Secretaria.
describe("SchoolFinance — meses da Secretaria (#558)", () => {
  it("avisa que a folha da escola não aparece nesses meses", () => {
    render(SchoolFinance, { props: { inep: "51171805", series: SERIES, categorias: CATEGORIAS, ano: 2026, mesesSecretaria: [3, 4, 5, 6, 7, 8] } });
    expect(screen.getByTestId("aviso-meses-secretaria")).toHaveTextContent(
      "De março a agosto de 2026, o município declarou a folha só no total da Secretaria, sem separar as escolas: nesses meses a folha desta escola não aparece");
  });
  it("um mês só", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2026, mesesSecretaria: [6] } });
    expect(screen.getByTestId("aviso-meses-secretaria")).toHaveTextContent("Em junho de 2026, o município declarou");
    expect(screen.getByTestId("aviso-meses-secretaria")).toHaveTextContent("nesse mês");
  });
  it("no painel da Secretaria, sem o aviso", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", mesesSecretaria: [3] } });
    expect(screen.queryByTestId("aviso-meses-secretaria")).toBeNull();
  });
});

// #567 (P1-FL-01 da P1): os docentes do Censo ao lado da folha.
describe("SchoolFinance — docentes da folha e do Censo (#567)", () => {
  const DOC = { folha_ano: 36, folha_por_mes: 26.5, censo: { docentes: 62, ano: 2025 },
    municipio: { magisterio: 1374, so_secretaria: 658, avisar: true } };
  it("mostra os dois números, o porquê e o aviso da Secretaria", () => {
    render(SchoolFinance, { props: { inep: "35070212", series: SERIES, categorias: CATEGORIAS, ano: 2026, docentes: DOC } });
    const b = screen.getByTestId("docentes-folha-censo");
    expect(b).toHaveTextContent("Docentes na folha: 36 em 2026 (26,5 por mês, em média). No Censo Escolar 2025: 62.");
    expect(b).toHaveTextContent("Os números podem diferir");
    expect(screen.getByTestId("aviso-so-secretaria")).toHaveTextContent(
      "Em 2026, 658 dos 1.374 profissionais do magistério do município aparecem só no total da Secretaria");
  });
  it("sem o aviso abaixo de 10%", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2025,
      docentes: { ...DOC, municipio: { magisterio: 3485, so_secretaria: 60, avisar: false } } } });
    expect(screen.getByTestId("docentes-folha-censo")).toBeInTheDocument();
    expect(screen.queryByTestId("aviso-so-secretaria")).toBeNull();
  });
  it("no painel da Secretaria, sem o bloco", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", docentes: DOC } });
    expect(screen.queryByTestId("docentes-folha-censo")).toBeNull();
  });
});

// #568 (P1-FL-02 da P1): meses, não "competências"; a soma das categorias.
describe("SchoolFinance — meses e a soma das categorias (#568)", () => {
  it("fala em meses", () => {
    setup();
    expect(screen.getByText("Meses com folha")).toBeInTheDocument();
    expect(screen.getByText(/No último mês \(dez\/2025\)/)).toBeInTheDocument();
    expect(screen.queryByText(/[Cc]ompetência/)).toBeNull();
  });
  it("explica a soma das categorias quando passa do total", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, totalProfissionais: 9 } });
    expect(screen.getByTestId("nota-soma-categorias")).toHaveTextContent("a soma (10) passa do total de profissionais (9)");
  });
  it("sem nota quando a soma fecha", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, totalProfissionais: 10 } });
    expect(screen.queryByTestId("nota-soma-categorias")).toBeNull();
  });
});

// #571 (QI-01 da P3): o salário do magistério da rede inteira.
describe("SchoolFinance — salário da rede (#571)", () => {
  const S = { pessoas: 2961, total: 6975, base: 2669, carga_comum: 18 };
  it("também no painel da Secretaria", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026, salarioRede: S } });
    expect(screen.getByTestId("salario-rede")).toHaveTextContent("Magistério na rede municipal em 2026: salário total R$ 6.975 e base R$ 2.669");
    expect(screen.getByTestId("salario-rede")).toHaveTextContent("sem conversão para 40 horas");
  });
  it("sem dado, sem a linha", () => {
    setup();
    expect(screen.queryByTestId("salario-rede")).toBeNull();
  });
});

// #575 (QH-01 da P5): o piso na rede inteira, só no painel da Secretaria.
describe("SchoolFinance — piso na rede (#575)", () => {
  const S = { pessoas: 6578, total: 5049, base: 4751, carga_comum: 30, carga_suspeita: false, piso: 5130.63, abaixo_piso: 1559, abaixo_piso_so_secretaria: 1421,
    abaixo_piso_situacao: { efetivo: 137, temporario: 1422, outros: 0 }, abaixo_piso_perfil: { carga: 30, base: 3212.71, piso_proporcional: 3847.97 } };
  it("no painel da Secretaria", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026, salarioRede: S } });
    expect(screen.getByTestId("piso-rede")).toHaveTextContent("1.559 profissionais do magistério, 1.421 deles só no total da Secretaria");
    expect(screen.getByTestId("piso-rede")).toHaveTextContent("Deles, 1.422 temporários e 137 efetivos");   // #597
    expect(screen.queryByTestId("link-lista-piso")).toBeNull();   // sem o código do município, sem link
  });
  it("#605: o custo até o piso na frase do painel", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026,
      salarioRede: { ...S, abaixo_piso_diferenca_mensal: 1027436.19, abaixo_piso_diferenca_situacao: { efetivo: 88137.53, temporario: 939298.66, outros: 0 } } } });
    expect(screen.getByTestId("piso-rede")).toHaveTextContent("faltam R$ 1.027.436,19 por mês (R$ 939.298,66 dos temporários e R$ 88.137,53 dos efetivos)");
  });
  it("#601: o link para a lista do ano", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026, salarioRede: S, municipioIbge: "5103403" } });
    expect(screen.getByTestId("link-lista-piso").getAttribute("href")).toBe("/municipio/piso?ibge=5103403&ano=2026");
  });
  it("#604: o aviso de que a folha não se compara ao ano anterior, nos dois painéis", () => {
    const C = { ano_anterior: 2025, comparavel: false, motivos: ["magisterio", "secretaria"], magisterio: 6578, magisterio_anterior: 3485, so_secretaria: 3141, so_secretaria_anterior: 60, pct_so_secretaria: 48, pct_so_secretaria_anterior: 2, abaixo_piso_anterior: 6 };
    const { unmount } = render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026, salarioRede: { ...S, comparacao_ano_anterior: C } } });
    expect(screen.getByTestId("quebra-ano")).toHaveTextContent("A folha de 2026 não se compara à de 2025");
    expect(screen.getByTestId("quebra-ano")).toHaveTextContent("Em 2025, 6 ficaram abaixo do piso.");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2026, salarioRede: { ...S, comparacao_ano_anterior: C } } });
    expect(screen.getByTestId("quebra-ano")).toBeInTheDocument();
  });
  it("#604: comparável, sem o aviso", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026,
      salarioRede: { ...S, comparacao_ano_anterior: { ano_anterior: 2025, comparavel: true, motivos: [] } } } });
    expect(screen.queryByTestId("quebra-ano")).toBeNull();
  });
  it("não no painel da escola", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2026, salarioRede: S } });
    expect(screen.getByTestId("salario-rede")).toBeInTheDocument();
    expect(screen.queryByTestId("piso-rede")).toBeNull();
  });
});

// #576 (QH-02 da P5): com a carga registrada, a falta está na fonte.
describe("SchoolFinance — mês incompleto com a carga registrada (#576)", () => {
  const INC = [{ mes: 9, nome: "setembro", registros: 3269, categorias: 2, registros_habitual: 9680, categorias_habitual: 4 }];
  const serie = [8, 9].map((m) => ({ ano: 2025, mes: String(m), mes_num: m, total_salario: 1000, total_profissionais: 10 }));
  it("com a data, diz que a planilha do SIOPE traz assim", () => {
    render(SchoolFinance, { props: { inep: "1", series: serie, categorias: CATEGORIAS, ano: 2025, mesesIncompletos: INC, cargaFolha: "2026-11-24" } });
    const a = screen.getByTestId("aviso-meses-incompletos");
    expect(a).toHaveTextContent("A planilha do SIOPE baixada em 24/11/2026 traz este mês assim: a falta está na fonte, e não na carga.");
    expect(a).not.toHaveTextContent("Pode ser a declaração");
  });
  it("sem a data, o texto de antes", () => {
    render(SchoolFinance, { props: { inep: "1", series: serie, categorias: CATEGORIAS, ano: 2025, mesesIncompletos: INC } });
    expect(screen.getByTestId("aviso-meses-incompletos")).toHaveTextContent("Pode ser a declaração do município ao SIOPE ou a carga");
  });
});

// #585 (QE-01 da P2): a folha detalhada do total da Secretaria.
describe("SchoolFinance — folha da Secretaria (#585)", () => {
  it("#610: no painel da rede, o botão leva à folha da rede inteira", async () => {
    render(SchoolFinance, { props: { inep: "35010919", series: SERIES, categorias: CATEGORIAS, origem: "rede" } });
    const b = screen.getByRole("button", { name: /Ver folha completa/ });
    expect(b).not.toBeDisabled();
    await fireEvent.click(b);
    expect(router.navigate).toHaveBeenCalledWith(expect.stringContaining("&rede=1"));
  });
  it("no painel da escola com gente só na Secretaria, o atalho", () => {
    render(SchoolFinance, { props: { inep: "35070212", series: SERIES, categorias: CATEGORIAS,
      docentes: { folha_ano: 36, folha_por_mes: 26.5, censo: null, municipio: { magisterio: 1374, so_secretaria: 658, avisar: true } } } });
    expect(screen.getByTestId("ver-folha-secretaria")).toBeInTheDocument();
  });
  it("sem ninguém só na Secretaria, sem o atalho", () => {
    setup();
    expect(screen.queryByTestId("ver-folha-secretaria")).toBeNull();
  });
});

// #589 (P1-FL-03): o salário da escola ao lado do da rede.
describe("SchoolFinance — salário da escola (#589)", () => {
  const REDE = { pessoas: 1374, total: 7186, base: 5572, carga_comum: 31, carga_suspeita: false };
  const ESC = { pessoas: 36, total: 9341, base: 6100, carga_comum: 30 };
  it("no painel da escola, ao lado da rede", () => {
    render(SchoolFinance, { props: { inep: "35070212", series: SERIES, categorias: CATEGORIAS, ano: 2026, salarioRede: REDE, salarioEscola: ESC } });
    expect(screen.getByTestId("salario-escola")).toHaveTextContent("Nesta escola em 2026: salário total R$ 9.341");
    expect(screen.getByTestId("salario-escola")).toHaveTextContent("30% acima da rede no salário total");
  });
  it("não no painel da Secretaria", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", salarioRede: REDE, salarioEscola: ESC } });
    expect(screen.queryByTestId("salario-escola")).toBeNull();
  });
});

// #610 (QE-01 da P2): o painel da rede municipal inteira, com o motivo do ano
// e de onde vem o total.
describe("SchoolFinance — rede inteira (#610)", () => {
  const R = (declaracao, extra = {}) => ({ declaracao, escolas_com_folha: 167, meses_escola: [], meses_secretaria: [],
    partes: { escolas: 472422467.32, secretaria: 17050529.49, fora: 0 }, ...extra });
  it("por escola no ano: a escola não aparece, e as partes do total", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, rede: R("escola") } });
    expect(screen.getByTestId("motivo-rede")).toHaveTextContent("Esta escola não aparece na folha do SIOPE de 2025, embora o município declare por escola (167 escolas).");
    expect(screen.getByTestId("motivo-rede")).toHaveTextContent("toda a rede municipal (escolas e total da Secretaria)");
    expect(screen.getByTestId("partes-rede")).toHaveTextContent("Desse total, R$ 472,4 mi nas escolas da lista do Censo e R$ 17,1 mi no total da Secretaria (sem escola).");
    expect(screen.getAllByText(/Rede municipal \(escolas e Secretaria\)/).length).toBeGreaterThan(0);
  });
  it("misto: os meses por escola e os da Secretaria", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026,
      rede: R("misto", { meses_escola: [1, 2], meses_secretaria: [3, 4, 5, 6, 7, 8], partes: { escolas: 58309950, secretaria: 295872843, fora: 28235 } }) } });
    expect(screen.getByTestId("motivo-rede")).toHaveTextContent("Em 2026, o município declarou a folha por escola em janeiro e fevereiro e só no total da Secretaria, sem separar as escolas, de março a agosto");
    expect(screen.getByTestId("partes-rede")).toHaveTextContent("R$ 58,3 mi nas escolas da lista do Censo, R$ 295,9 mi no total da Secretaria (sem escola) e R$ 28 mil em escolas que o Censo não lista.");
  });
  it("só na Secretaria: o motivo, sem as partes", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2024,
      rede: R("secretaria", { escolas_com_folha: 0, partes: { escolas: 0, secretaria: 2000, fora: 0 } }) } });
    expect(screen.getByTestId("motivo-rede")).toHaveTextContent("Em 2024, o município declarou a folha só no total da Secretaria, sem separar as escolas.");
    expect(screen.queryByTestId("partes-rede")).toBeNull();
  });
});

describe("SchoolFinance — a folha e o Fundeb (#611)", () => {
  const F = { ano_receita: 2025, referencia: 0, receita: 587981545.84, complementacao: 2600428.8, pago_70: 457200000,
    parte_70: 77.8, meses_folha: 12, custo_piso_ano: 13400000, parte_custo_piso: 2.3, parte_70_com_piso: 80.0,
    fonte: "SICONFI (Tesouro Nacional), DCA, Anexo I-C", carregado_em: "2026-11-27" };

  it("ano com receita: a parte paga pela parcela de 70% e com o piso", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: F, porFonte: { fundeb_70: 1, fundeb_30: 0, outras: 0, total: 1 } } });
    expect(screen.getByTestId("folha-fundeb-0")).toHaveTextContent(
      "Em 2025, a rede pagou R$ 457,2 mi da remuneração pela parcela de 70% do Fundeb: 77,8% da receita do Fundeb do ano (R$ 588,0 mi, com R$ 2,6 mi da complementação da União).");
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent(
      "Pôr todos no piso somaria cerca de R$ 13,4 milhões no ano (13 salários, pelo piso proporcional à carga): a parte paga pela parcela de 70% iria a 80,0% da receita.");
    expect(screen.getByTestId("folha-fundeb-aviso")).toHaveTextContent("Não é a verificação do mínimo de 70%");
    expect(screen.getByTestId("folha-fundeb-aviso")).toHaveTextContent("carregada em 27/11/2026");
    expect(screen.getByTestId("aviso-minimo-legal")).toHaveTextContent('bloco "A folha e o Fundeb"');
  });

  it("adequação pequena: a parte fica praticamente a mesma", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: { ...F, custo_piso_ano: 29763.89, parte_70_com_piso: 77.8 } } });
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent(
      "Pôr todos no piso somaria cerca de R$ 29,8 mil no ano (13 salários, pelo piso proporcional à carga): a parte paga pela parcela de 70% ficaria praticamente a mesma (77,8% da receita).");
  });

  it("folha de poucos meses: avisa que a parte é do que foi declarado", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: { ...F, meses_folha: 2, custo_piso_ano: 0 } } });
    expect(screen.getByTestId("folha-fundeb-0")).toHaveTextContent("A folha do SIOPE tem só 2 meses do ano: a parte do ano inteiro é maior.");
    expect(screen.queryByTestId("folha-fundeb-1")).toBeNull();
  });

  it("ano sem receita: a adequação contra o último ano publicado", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2026,
      fundeb: { ...F, referencia: 1, pago_70: null, parte_70: null, parte_70_com_piso: null } } });
    expect(screen.getByTestId("folha-fundeb-0")).toHaveTextContent(
      "A receita do Fundeb de 2026 ainda não foi publicada: o balanço anual (DCA) sai até 30 de abril do ano seguinte. A última publicada é a de 2025: R$ 588,0 mi, com R$ 2,6 mi da complementação da União.");
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent(
      "Pôr todos no piso custaria cerca de R$ 13,4 milhões no ano (13 salários, pelo piso proporcional à carga), o equivalente a 2,3% da receita do Fundeb de 2025.");
  });

  it("a nota da folha completa diz que lista a rede inteira (#610)", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025 } });
    expect(screen.getByTestId("nota-folha-rede")).toHaveTextContent("A folha detalhada lista toda a rede municipal no mês");
  });

  it("sem o bloco no painel da escola ou sem receita", () => {
    const { unmount } = render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2025, fundeb: F } });
    expect(screen.queryByTestId("folha-fundeb")).toBeNull();
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: null } });
    expect(screen.queryByTestId("folha-fundeb")).toBeNull();
  });

  it("#650: a nota do Fundeb fora do comum", () => {
    const { unmount } = render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: { ...F, nota: "acima_100" } } });
    expect(screen.getByTestId("folha-fundeb-nota")).toHaveTextContent("passa de 100% da receita do ano: pode ser saldo do ano anterior ou erro de declaração");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: F } });
    expect(screen.queryByTestId("folha-fundeb-nota")).toBeNull();
  });

  it("#664: a estimativa do Fundeb acima de 100% descartada no painel", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025,
      fundeb: { ...F, meses_incompletos: [4, 6], parte_70_estimada: null, pago_70_estimado: null, estimada_descartada: 122.4, nota: "estimativa_acima_100" } } });
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent(
      "Abril e junho vieram pela metade ou faltam na folha do SIOPE. Com esses meses no valor de um mês típico, a parte passaria de 100% da receita (122,4%): esses meses podem ter sido pagos por outra fonte, e a estimativa não vale. Vale a parte declarada, acima.");
    expect(screen.queryByTestId("folha-fundeb-nota")).toBeNull();
  });

  it("#659: a folha por aluno da rede inteira, a mesma da comparação, com o link", () => {
    const x = { uf: "MT", ano: 2025, matriculas: 856, folha_total: 9321935, folha_total_estimada: 9895000,
      folha_por_aluno: 11560, folha_por_aluno_declarada: 10890, meses_estimados: [1, 3, 11] };
    const { unmount } = render(SchoolFinance, { props: { inep: null, porMunicipio: true, municipioIbge: "5107776", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, folhaPorAlunoRede: x } });
    expect(screen.getByTestId("folha-aluno-rede")).toHaveTextContent("Folha por aluno da rede");
    expect(screen.getByTestId("folha-aluno-rede-declarada")).toHaveTextContent("estimada; declarada R$");
    expect(screen.getByTestId("folha-aluno-rede-texto")).toHaveTextContent(
      "A folha inteira declarada ao SIOPE (escolas, Secretaria e apoio) sobre as 856 matrículas da rede municipal, com os 3 meses pela metade ou que faltam no valor de um mês típico. É a conta da comparação das redes.");
    expect(screen.getByTestId("link-comparar-redes-painel")).toHaveAttribute("href", "/municipio/comparar-redes?uf=MT&ano=2025&destaque=5107776");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2025, folhaPorAlunoRede: x } });
    expect(screen.queryByTestId("folha-aluno-rede")).toBeNull();
  });

  it("#667: o peso da estimativa e a marca frágil no painel, como na comparação", () => {
    const x = { uf: "MT", ano: 2025, matriculas: 1000, folha_total: 7661000, folha_total_estimada: 9058000,
      folha_por_aluno: 9058, folha_por_aluno_declarada: 7661, meses_estimados: [11, 12], peso_estimativa: 18.2, estimativa_fragil: true, fragil_min_peso: 10 };
    const { unmount } = render(SchoolFinance, { props: { inep: null, porMunicipio: true, municipioIbge: "5106505", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, folhaPorAlunoRede: x } });
    expect(screen.getByTestId("folha-aluno-rede-declarada")).toHaveTextContent("(+18,2%)");
    expect(screen.getByTestId("folha-aluno-rede-fragil")).toHaveTextContent("estimativa frágil");
    expect(screen.getByTestId("folha-aluno-rede-texto")).toHaveTextContent(
      "A estimativa soma 18,2% à declarada, acima do corte de 10%: é uma estimativa frágil, como na comparação.");
    unmount();
    render(SchoolFinance, { props: { inep: null, porMunicipio: true, municipioIbge: "5107954", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025,
      folhaPorAlunoRede: { ...x, folha_por_aluno: 9996, folha_por_aluno_declarada: 9995, meses_estimados: [7, 8, 9, 10, 11, 12], peso_estimativa: 0, estimativa_fragil: false } } });
    expect(screen.queryByTestId("folha-aluno-rede-fragil")).toBeNull();
  });

  it("#650: o aviso da declaração parcial provável, só no painel da rede", () => {
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf", n: 141 };
    const { unmount } = render(SchoolFinance, { props: { inep: null, porMunicipio: true, series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, declaracaoParcial: p } });
    expect(screen.getByTestId("aviso-declaracao-parcial")).toHaveTextContent(
      "Declaração parcial provável: em 2025, a folha declarada ao SIOPE tem 15 profissionais do magistério para 1.637 alunos da rede municipal "
      + "(109,1 por profissional, mais de 2,5 vezes a mediana das redes municipais da UF (12,6)).");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2025, declaracaoParcial: p } });
    expect(screen.queryByTestId("aviso-declaracao-parcial")).toBeNull();
  });
});

describe("SchoolFinance — a porta do painel da rede (#614)", () => {
  const L = "/municipio/financeiro?codigo_ibge=5103403&ano=2025";

  it("escola com folha própria: o link do painel da rede e o do aviso da fonte", () => {
    render(SchoolFinance, { props: { inep: "51171805", series: SERIES, categorias: CATEGORIAS, ano: 2025, linkRede: L,
      porFonte: { fundeb_70: 1, fundeb_30: 0, outras: 0, total: 1 } } });
    expect(screen.getByTestId("link-painel-rede")).toHaveAttribute("href", L);
    expect(screen.getByTestId("link-painel-rede")).toHaveTextContent("Ver o painel da rede municipal (total, Fundeb e piso)");
    expect(screen.getByTestId("link-fundeb-rede")).toHaveAttribute("href", L);
  });

  it("escola sem folha própria: o painel da rede e o link pelo município", () => {
    render(SchoolFinance, { props: { inep: "51091194", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, linkRede: L } });
    expect(screen.getByText("Painel da rede municipal — não desta escola")).toBeInTheDocument();
    expect(screen.getByTestId("link-painel-rede")).toHaveTextContent("Abrir o painel da rede pelo município");
  });

  it("sem link fora da rede municipal", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, ano: 2025 } });
    expect(screen.queryByTestId("link-painel-rede")).toBeNull();
  });

  it("pelo município: sem 'não desta escola' e a folha completa pelo município", async () => {
    render(SchoolFinance, { props: { inep: null, porMunicipio: true, municipioIbge: "5103403", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025,
      rede: { declaracao: "secretaria", escolas_com_folha: 0, meses_escola: [], meses_secretaria: [1, 12], partes: { escolas: 0, secretaria: 3000, fora: 0 } } } });
    expect(screen.queryByText(/não desta escola/)).toBeNull();
    expect(screen.getByTestId("motivo-rede")).toHaveTextContent("Em 2025, o município declarou a folha só no total da Secretaria, sem separar as escolas.");
    await fireEvent.click(screen.getByRole("button", { name: "Ver folha completa →" }));
    expect(router.navigate).toHaveBeenCalledWith(expect.stringMatching(/^\/escola\/payroll\?codigo_ibge=5103403&date=/));
  });
});

describe("SchoolFinance — a parte do Fundeb com meses pela metade (#618)", () => {
  const F = { ano_receita: 2025, referencia: 0, receita: 587981545.84, complementacao: 2600428.8, pago_70: 457166369.05,
    parte_70: 77.8, meses_folha: 12, custo_piso_ano: 0, fonte: "SICONFI", carregado_em: "2026-11-27",
    meses_incompletos: [9, 10], pago_70_estimado: 487000000, parte_70_estimada: 82.8 };

  it("diz os meses e dá a parte estimada", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, fundeb: F } });
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent(
      "Setembro e outubro vieram pela metade ou faltam na folha do SIOPE: a parte acima fica abaixo da real. Com esses meses no valor de um mês típico (a mediana dos meses completos, sem dezembro), a parte seria de cerca de 82,8% (estimativa).");
  });

  it("um mês só, no singular; sem mês incompleto, sem a frase", () => {
    const { unmount } = render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025,
      fundeb: { ...F, meses_incompletos: [6] } } });
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent("Junho veio pela metade ou falta na folha do SIOPE");
    expect(screen.getByTestId("folha-fundeb-1")).toHaveTextContent("Com esse mês no valor de um mês típico");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025,
      fundeb: { ...F, meses_incompletos: [], parte_70_estimada: null } } });
    expect(screen.queryByTestId("folha-fundeb-1")).toBeNull();
  });
});

describe("SchoolFinance — a folha por aluno nas escolas (#619)", () => {
  const X = { ano_censo: 2025, meses: [1, 2, 3, 4, 5, 6, 7, 8, 11, 12], escolas: 167, sem_matricula: 2, secretaria: 16554918.12,
    grupos: [
      { etapa: "outras", escolas: 81, mediana: 6922,
        menor: { cod_inep: "1", escola: "EMEB A", nivel: null, por_aluno: 4002 },
        maior: { cod_inep: "2", escola: "EMEB B", nivel: "Nível V", por_aluno: 11058 },
        niveis: [
          { nivel: "Nível IV", escolas: 25, mediana: 6523, min: 4552, max: 10478, poucas: false },
          { nivel: "Nível V", escolas: 26, mediana: 7381, min: 5838, max: 11058, poucas: false },
          { nivel: "Nível VI", escolas: 1, mediana: 8072, min: 8072, max: 8072, poucas: true },
          { nivel: "sem INSE", escolas: 29, mediana: 6633, min: 4002, max: 9271, poucas: false },
        ] },
      { etapa: "infantil", escolas: 86, mediana: 17353,
        menor: { cod_inep: "3", escola: "EMEB C", nivel: null, por_aluno: 5906 },
        maior: { cod_inep: "4", escola: "CEIC D", nivel: null, por_aluno: 26011 },
        niveis: [{ nivel: "sem INSE", escolas: 86, mediana: 17353, min: 5906, max: 26011, poucas: false }] },
    ] };
  const props = (porAluno, extra = {}) => ({ props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno, ...extra } });

  it("compara o nível mais baixo com o mais alto (com 3 escolas ou mais)", () => {
    render(SchoolFinance, props(X));
    expect(screen.getByTestId("por-aluno-compara")).toHaveTextContent(
      "Nas escolas de nível socioeconômico mais baixo (INSE nível IV, 25 escolas), a mediana é de R$ 6.523 por aluno; nas de INSE nível V (26 escolas), R$ 7.381: as mais vulneráveis recebem menos por aluno.");
    expect(screen.getByText(/Em 2025, a folha de cada escola dividida pelas matrículas do Censo 2025/)).toBeInTheDocument();
  });

  it("as linhas por nível, as poucas escolas, os extremos e a creche à parte", () => {
    render(SchoolFinance, props(X));
    const out = screen.getByTestId("por-aluno-outras");
    expect(out).toHaveTextContent("INSE nível IV · 25 escolas · mediana R$ 6.523 por aluno (de R$ 4.552 a R$ 10.478)");
    expect(out).toHaveTextContent("INSE nível VI · 1 escola · mediana R$ 8.072 por aluno · poucas escolas: leitura frágil");
    expect(out).toHaveTextContent("Menor folha por aluno: EMEB A (R$ 4.002, sem INSE); maior: EMEB B (R$ 11.058, INSE nível V).");
    expect(screen.getByTestId("por-aluno-infantil")).toHaveTextContent("Escolas só de educação infantil (creche e pré-escola): 86 escolas");
    expect(screen.getByTestId("por-aluno-fora")).toHaveTextContent(
      "Ficam de fora: R$ 16,6 mi da folha no total da Secretaria (sem escola), 2 escolas com folha e sem matrícula no Censo e os meses incompletos ou declarados só na Secretaria.");
    expect(screen.getByTestId("por-aluno-aviso")).toHaveTextContent("não é a avaliação legal da equidade (VAAR)");
  });

  it("níveis parecidos: praticamente a mesma; um nível só: sem comparação", () => {
    const parecido = structuredClone(X);
    parecido.grupos[0].niveis[1].mediana = 6600;
    const { unmount } = render(SchoolFinance, props(parecido));
    expect(screen.getByTestId("por-aluno-compara")).toHaveTextContent("a folha por aluno é praticamente a mesma");
    unmount();
    const um = structuredClone(X);
    um.grupos[0].niveis = um.grupos[0].niveis.filter((y) => y.nivel !== "Nível V");
    render(SchoolFinance, props(um));
    expect(screen.queryByTestId("por-aluno-compara")).toBeNull();
  });

  it("ano com poucos meses por escola: diz por que não calcula", () => {
    render(SchoolFinance, props({ indisponivel: "poucos_meses_por_escola", meses: 2, minimo: 6 }, { ano: 2026 }));
    expect(screen.getByTestId("por-aluno-indisponivel")).toHaveTextContent(
      "Em 2026, a folha por escola tem só 2 meses completos: a folha por aluno nas escolas não é calculada (são precisos 6).");
    expect(screen.queryByTestId("folha-por-aluno")).toBeNull();
  });

  it("fora do painel da rede, sem o bloco", () => {
    render(SchoolFinance, props(X, { origem: "escola" }));
    expect(screen.queryByTestId("folha-por-aluno")).toBeNull();
  });
});

describe("SchoolFinance — a folha por aluno da escola (#622)", () => {
  const E = { ano_censo: 2025, meses: [1, 2, 3, 4, 5, 6, 7, 8, 11, 12], etapa: "outras", nivel: null, matriculas: 1292,
    por_aluno: 4002, escolas_etapa: 81, posicao: 1, mediana_etapa: 6922, escolas_nivel: null, mediana_nivel: null,
    prof_100: 8.4, prof_100_mediana: 12.5 };
  const props = (x, extra = {}) => ({ props: { inep: "51171805", series: SERIES, categorias: CATEGORIAS, ano: 2025, porAlunoEscola: x, ...extra } });

  it("a escola contra a mediana da etapa, a posição e os profissionais por aluno", () => {
    render(SchoolFinance, props(E, { linkRede: "/municipio/financeiro?codigo_ibge=5103403&ano=2025" }));
    expect(screen.getByTestId("por-aluno-escola")).toHaveTextContent(
      "Em 2025, a folha desta escola foi de R$ 4.002 por aluno (1.292 matrículas no Censo 2025): a menor das 81 escolas da rede com ensino fundamental ou outras etapas, 42% abaixo da mediana delas (R$ 6.922).");
    expect(screen.getByTestId("por-aluno-escola-nivel")).toHaveTextContent("A escola não tem INSE (sem SAEB): a comparação é só pela etapa.");
    expect(screen.getByTestId("por-aluno-escola-prof")).toHaveTextContent(
      "Na folha, 8,4 profissionais por 100 alunos, contra 12,5 na mediana dessas escolas: menos gente por aluno ajuda a explicar a folha menor.");
    expect(screen.getByRole("link", { name: "Ver todas as escolas no painel da rede" })).toBeInTheDocument();
  });

  it("no meio da lista, com o nível; parecida com a rede", () => {
    render(SchoolFinance, props({ ...E, posicao: 12, por_aluno: 6900, nivel: "Nível IV", escolas_nivel: 25, mediana_nivel: 6523, prof_100: 12.3 }));
    expect(screen.getByTestId("por-aluno-escola")).toHaveTextContent("a 12ª menor das 81 escolas da rede com ensino fundamental ou outras etapas, igual à mediana delas (R$ 6.922).");
    expect(screen.getByTestId("por-aluno-escola-nivel")).toHaveTextContent("Entre as 25 escolas de INSE nível IV dessa etapa, a mediana é R$ 6.523.");
    expect(screen.getByTestId("por-aluno-escola-prof")).toHaveTextContent("parecido com as outras escolas: a diferença vem mais do salário e da carga horária.");
  });

  it("a maior; nível com poucas escolas", () => {
    render(SchoolFinance, props({ ...E, posicao: 81, por_aluno: 11058, nivel: "Nível VI", prof_100: 16 }));
    expect(screen.getByTestId("por-aluno-escola")).toHaveTextContent("a maior das 81 escolas");
    expect(screen.getByTestId("por-aluno-escola")).toHaveTextContent("60% acima da mediana delas");
    expect(screen.getByTestId("por-aluno-escola-nivel")).toHaveTextContent("Há menos de 3 escolas de INSE nível VI nessa etapa");
    expect(screen.getByTestId("por-aluno-escola-prof")).toHaveTextContent("mais gente por aluno ajuda a explicar a folha maior.");
  });

  it("sem a conta: diz por quê; no painel da rede, sem o bloco da escola", () => {
    const { unmount } = render(SchoolFinance, props({ indisponivel: "poucos_meses_por_escola", meses: 2, minimo: 6 }, { ano: 2026 }));
    expect(screen.getByTestId("por-aluno-escola-indisponivel")).toHaveTextContent("Em 2026, a folha por escola tem só 2 meses completos");
    unmount();
    render(SchoolFinance, props(E, { origem: "rede" }));
    expect(screen.queryByTestId("folha-por-aluno-escola")).toBeNull();
  });
});

describe("SchoolFinance — a lista das escolas da folha por aluno (#625)", () => {
  const L = [
    { cod_inep: "1", escola: "EMEB A", etapa: "outras", nivel: null, matriculas: 1292, por_aluno: 4002, prof_100: 8.4 },
    { cod_inep: "2", escola: "EMEB B", etapa: "outras", nivel: "Nível IV", matriculas: 300, por_aluno: 6523, prof_100: 12.5 },
    { cod_inep: "3", escola: "CEIC C", etapa: "infantil", nivel: null, matriculas: 120, por_aluno: 17353, prof_100: 20 },
  ];
  const X = { ano_censo: 2025, meses: [1, 2, 3], escolas: 3, sem_matricula: 0, secretaria: 0, lista: L,
    grupos: [{ etapa: "outras", escolas: 2, mediana: 5262, menor: L[0], maior: L[1],
      niveis: [{ nivel: "Nível IV", escolas: 1, mediana: 6523, min: 6523, max: 6523, poucas: true }] }] };
  const linhas = () => screen.getAllByTestId("linha-escola").map((tr) => tr.querySelector("td").textContent);

  it("lista as escolas, com o link do painel de cada uma no ano", () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X } });
    expect(screen.getByText("Ver as 3 escolas, uma a uma")).toBeInTheDocument();
    expect(linhas()).toEqual(["EMEB A", "EMEB B", "CEIC C"]);
    expect(screen.getByRole("link", { name: "EMEB A" })).toHaveAttribute("href", "/escola/financeiro?inep=1&ano=2025");
    expect(screen.getAllByTestId("linha-escola")[0]).toHaveTextContent("R$ 4.002");
    expect(screen.getAllByTestId("linha-escola")[0]).toHaveTextContent("8,4");
  });

  it("#675: as escolas municipais sem folha, com o aviso acima do corte", async () => {
    const lista = Array.from({ length: 9 }, (_, i) => ({ cod_inep: String(100 + i), escola: `EM RURAL ${i + 1}`, matriculas: 300 - i }));
    const sf = { escolas: 15, com_folha: 6, matriculas: 3666, matriculas_sem: 1922, pct: 52.4, aviso: true, aviso_pct: 20, lista };
    const { unmount } = render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X, escolasSemFolha: sf } });
    expect(screen.getByTestId("escolas-com-folha")).toHaveTextContent("6 de 15 escolas municipais do Censo com folha declarada no ano (48% das matrículas).");
    expect(screen.getByTestId("aviso-sem-folha")).toHaveTextContent("9 escolas municipais, com 52,4% das matrículas, não têm nenhuma linha na folha do SIOPE.");
    expect(screen.queryByTestId("lista-sem-folha")).toBeNull();
    await fireEvent.click(screen.getByTestId("ver-sem-folha"));
    expect(screen.getByTestId("lista-sem-folha")).toHaveTextContent("EM RURAL 1 (300 matrículas)");
    unmount();
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X,
      escolasSemFolha: { escolas: 6, com_folha: 5, matriculas: 856, matriculas_sem: 100, pct: 11.7, aviso: false, lista: [{ cod_inep: "9", escola: "EM X", matriculas: 100 }] } } });
    expect(screen.getByTestId("escolas-com-folha")).toHaveTextContent("5 de 6 escolas municipais");
    expect(screen.queryByTestId("aviso-sem-folha")).toBeNull();
    expect(screen.getByTestId("lista-sem-folha")).toHaveTextContent("EM X (100 matrículas)");
  });

  it("filtra pelo nível e pela etapa, e ordena", async () => {
    render(SchoolFinance, { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X } });
    await fireEvent.change(screen.getByTestId("filtro-etapa"), { target: { value: "infantil" } });
    expect(linhas()).toEqual(["CEIC C"]);
    expect(screen.getByTestId("lista-contagem")).toHaveTextContent("1 escola");
    await fireEvent.change(screen.getByTestId("filtro-etapa"), { target: { value: "" } });
    await fireEvent.change(screen.getByTestId("filtro-nivel"), { target: { value: "Nível IV" } });
    expect(linhas()).toEqual(["EMEB B"]);
    await fireEvent.change(screen.getByTestId("filtro-nivel"), { target: { value: "" } });
    await fireEvent.click(screen.getByRole("button", { name: /Folha por aluno/ }));
    expect(linhas()).toEqual(["CEIC C", "EMEB B", "EMEB A"]);
  });
});

describe("SchoolFinance — o custo de levar à mediana (#628)", () => {
  const L = [
    { cod_inep: "1", escola: "E1", etapa: "outras", nivel: "Nível IV", matriculas: 100, por_aluno: 5000, prof_100: 8 },
    { cod_inep: "2", escola: "E2", etapa: "outras", nivel: "Nível IV", matriculas: 200, por_aluno: 6000, prof_100: 9 },
    { cod_inep: "3", escola: "E3", etapa: "outras", nivel: "Nível IV", matriculas: 100, por_aluno: 8000, prof_100: 12 },
    { cod_inep: "4", escola: "E4", etapa: "outras", nivel: "Nível V", matriculas: 100, por_aluno: 7000, prof_100: 11 },
  ];
  const X = { ano_censo: 2025, meses: [1, 2, 3, 4, 5, 6], escolas: 4, sem_matricula: 0, secretaria: 0, lista: L,
    grupos: [{ etapa: "outras", escolas: 4, mediana: 6500, menor: L[0], maior: L[2], niveis: [
      { nivel: "Nível IV", escolas: 3, mediana: 6000, min: 5000, max: 8000, poucas: false },
      { nivel: "Nível V", escolas: 1, mediana: 7000, min: 7000, max: 7000, poucas: true }] }] };
  const props = { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X, salarioRede: { total: 5000 } } };

  it("padrão: o nível mais baixo; o custo, os profissionais e as escolas marcadas", () => {
    render(SchoolFinance, props);
    expect(screen.getByTestId("reforco-texto")).toHaveTextContent(
      "Levar à mediana da rede (R$ 6.500 por aluno) as 2 das 3 escolas de INSE nível IV que estão abaixo dela somaria cerca de R$ 250 mil por ano, o equivalente a cerca de 4 profissionais pelo salário típico do magistério da rede (R$ 5.000 por mês, 13 salários).");
    expect(screen.getAllByTestId("marca-reforco")).toHaveLength(2);
  });

  it("trocar os níveis refaz a conta", async () => {
    render(SchoolFinance, props);
    const [iv, v] = screen.getAllByTestId("reforco-nivel");
    await fireEvent.click(v);
    expect(screen.getByTestId("reforco-texto")).toHaveTextContent("as 2 das 4 escolas de INSE nível IV ou V");
    await fireEvent.click(iv);
    expect(screen.getByTestId("reforco-texto")).toHaveTextContent("A escola de INSE nível V não está abaixo da mediana da rede (R$ 6.500 por aluno).");
    await fireEvent.click(v);
    expect(screen.getByTestId("reforco-texto")).toHaveTextContent("Escolha ao menos um nível.");
  });
});

describe("SchoolFinance — a folha por aluno e o IDEB (#627)", () => {
  const P = (i, pa, ideb, nivel) => ({ cod_inep: String(i), escola: `E${i}`, nivel, por_aluno: pa, ideb, ano: 2023 });
  const IDEB = [
    { etapa: "fundamental_i", rotulo: "anos iniciais", ano_ideb: 2023, escolas: 73, sem_ideb: 8, correlacao: 0.11,
      ideb_metade_menor: 5.34, ideb_metade_maior: 5.59, pontos: [P(1, 5000, 5.1, "Nível IV"), P(2, 7000, 5.6, "Nível V"), P(3, 9000, 5.2, null)] },
    { etapa: "fundamental_ii", rotulo: "anos finais", ano_ideb: 2023, escolas: 28, sem_ideb: 53, correlacao: 0.45,
      ideb_metade_menor: 3.99, ideb_metade_maior: 4.58, pontos: [P(4, 5000, 3.8, "Nível IV"), P(5, 7000, 4.4, "Nível V"), P(6, 9000, 4.9, "Nível VI")] },
  ];
  const X = { ano_censo: 2025, meses: [1, 2, 3, 4, 5, 6], escolas: 6, sem_matricula: 0, secretaria: 0, lista: [], grupos: [], ideb: IDEB };
  const props = { props: { inep: "1", series: SERIES, categorias: CATEGORIAS, origem: "rede", ano: 2025, porAluno: X } };

  it("a frase de cada etapa: a correlação, a força, as metades e o aviso de poucas escolas", () => {
    render(SchoolFinance, props);
    expect(screen.getByTestId("ideb-texto-fundamental_i")).toHaveTextContent(
      "Anos iniciais (IDEB 2023, 73 escolas): correlação de 0,11, quase nula. IDEB médio de 5,34 na metade com menos folha por aluno e de 5,59 na com mais.");
    expect(screen.getByTestId("ideb-texto-fundamental_ii")).toHaveTextContent(
      "Anos finais (IDEB 2023, 28 escolas): correlação de 0,45, moderada, positiva. IDEB médio de 3,99 na metade com menos folha por aluno e de 4,58 na com mais. Poucas escolas: não dá para concluir.");
    expect(screen.getByTestId("ideb-aviso")).toHaveTextContent("Associação não é causa.");
    expect(screen.getByTestId("ideb-aviso")).toHaveTextContent("Escolas sem IDEB na etapa ficam de fora (8 nos anos iniciais, 53 nos anos finais).");
  });

  it("cada ponto leva ao painel da escola; a legenda e o tooltip", async () => {
    render(SchoolFinance, props);
    expect(screen.getByRole("link", { name: "E1: R$ 5.000 por aluno, IDEB 5,1" })).toHaveAttribute("href", "/escola/financeiro?inep=1&ano=2025");
    expect(screen.getByTestId("legenda-inse")).toHaveTextContent("INSE nível IV");
    expect(screen.getByTestId("legenda-inse")).toHaveTextContent("Sem INSE");
    const alvo = screen.getByRole("link", { name: "E2: R$ 7.000 por aluno, IDEB 5,6" }).querySelector("circle");
    await fireEvent.mouseEnter(alvo);
    expect(screen.getByTestId("ideb-tooltip")).toHaveTextContent("E2");
  });

  it("sem IDEB: sem o painel", () => {
    render(SchoolFinance, { props: { ...props.props, porAluno: { ...X, ideb: [] } } });
    expect(screen.queryByTestId("folha-ideb")).toBeNull();
  });
});

describe("SchoolFinance — o IDEB da escola contra o das parecidas (#631)", () => {
  const G = { etapa: "fundamental_i", rotulo: "anos iniciais", ano_ideb: 2023, escolas: 72, sem_ideb: 9, correlacao: 0.14,
    ideb_metade_menor: 5.34, ideb_metade_maior: 5.61,
    pontos: [
      { cod_inep: "51088541", escola: "EMEB ORZINA", nivel: "Nível IV", por_aluno: 4552, ideb: 5.0, ano: 2023 },
      { cod_inep: "2", escola: "E2", nivel: "Nível IV", por_aluno: 6000, ideb: 5.6, ano: 2023 },
      { cod_inep: "3", escola: "E3", nivel: "Nível V", por_aluno: 7000, ideb: 6.0, ano: 2023 },
    ] };
  const E = { ano_censo: 2025, meses: [1, 2, 3, 4, 5, 6], etapa: "outras", nivel: "Nível IV", matriculas: 836, por_aluno: 4552,
    escolas_etapa: 81, posicao: 3, mediana_etapa: 6922, escolas_nivel: 25, mediana_nivel: 6523, prof_100: 9.3, prof_100_mediana: 12.5,
    ideb: [{ etapa: "fundamental_i", rotulo: "anos iniciais", ano: 2023, ideb_escola: 5.0, escolas_nivel: 25, mediana_nivel: 5.4,
      escolas: 72, mediana_rede: 5.6, grupo: G }] };
  const props = (x) => ({ props: { inep: "51088541", series: SERIES, categorias: CATEGORIAS, ano: 2025, porAlunoEscola: x } });

  it("o IDEB da escola contra o do mesmo INSE e o da rede, e o gráfico com a escola destacada", () => {
    render(SchoolFinance, props(E));
    expect(screen.getByTestId("ideb-escola-fundamental_i")).toHaveTextContent(
      "IDEB dos anos iniciais (2023): 5,0 nesta escola, contra 5,4 nas 25 escolas de INSE nível IV e 5,6 na rede (mediana de 72 escolas): abaixo da rede.");
    expect(screen.getByText("A folha por aluno e o IDEB: esta escola na rede")).toBeInTheDocument();
    expect(screen.getAllByTestId("ponto-destaque")).toHaveLength(1);
    expect(screen.getByTestId("legenda-destaque")).toHaveTextContent("Esta escola");
  });

  it("sem IDEB: diz por quê e não mostra o gráfico; ensino médio no singular", () => {
    const { unmount } = render(SchoolFinance, props({ ...E, ideb: [] }));
    expect(screen.getByTestId("ideb-escola-sem")).toHaveTextContent("A escola não tem IDEB na edição mais recente");
    expect(screen.queryByTestId("folha-ideb")).toBeNull();
    unmount();
    render(SchoolFinance, props({ ...E, nivel: null, ideb: [{ ...E.ideb[0], etapa: "ensino_medio", rotulo: "ensino médio", ideb_escola: 5.6, escolas_nivel: null, mediana_nivel: null }] }));
    expect(screen.getByTestId("ideb-escola-ensino_medio")).toHaveTextContent("IDEB do ensino médio (2023): 5,6 nesta escola, contra 5,6 na rede (mediana de 72 escolas): igual à da rede.");
  });
});

