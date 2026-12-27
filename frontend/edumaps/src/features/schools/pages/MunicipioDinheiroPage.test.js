// src/features/schools/pages/MunicipioDinheiroPage.test.js
// #722: a página pública "o dinheiro da educação no município".
import { describe, it, expect, vi, beforeEach, afterEach } from "vitest";
import { render, screen, fireEvent, within } from "@testing-library/svelte";
import { ApiError } from "@/shared/api/client.js";

const mocks = vi.hoisted(() => ({ getCityDinheiro: vi.fn(), baixarCityDinheiroCsv: vi.fn() }));
vi.mock("../api/schoolApi.js", () => mocks);

import MunicipioDinheiroPage from "./MunicipioDinheiroPage.svelte";

const linha = (subfuncao, nome, dot, emp, liq, pago, alerta = null) => ({
  subfuncao, nome, dotacao_atualizada: dot, empenhado: emp, liquidado: liq, pago,
  pct_empenhado: (100 * emp) / dot, pct_liquidado: (100 * liq) / dot, pct_pago: pago == null ? null : (100 * pago) / dot, alerta });

const COMPLETO = {
  municipio: { codigo_ibge: "3554102", nome: "Taubaté", uf: "SP" },
  amazonia_legal: { dentro: true, edicao: 2024 },
  repasse_por_aluno: { ano: 2025, ano_censo: 2025, repasse_por_aluno: 450, complementacao_fundeb_por_aluno: 120, mediana_porte: 500, redes_porte: 30, vs_mediana_porte: -10 },
  aviso: 'Só dados públicos e agregados. "—" ou "sem dado" é ausência de dado, nunca zero.',
  repasses: { linhas: [{ ano: 2025, programa: "FUNDEB", valor: 1100, rotulo: "Complementação da União ao Fundeb", acao: "00SB" },
    { ano: 2025, programa: "PNAE", valor: 400, rotulo: "Alimentação escolar (PNAE)", acao: "00PI" },
    { ano: 2025, programa: "PDDE", valor: 300, rotulo: "Dinheiro Direto na Escola (PDDE)", acao: "0515" }],
    nota_pdde: "O PDDE desta tabela é o de todas as UEx do município (escolas municipais e estaduais); a divisão por rede está na seção 2.",
    fonte: { nome: "CGU, Portal da Transparência", data_carga: "2026-12-02" } },
  pdde: { anos: [{ ano: 2025, total_uex: 550, n_uex: 3, sem_escola_ligada: 50, mes_usual_municipio: 6, mes_usual_municipio_nome: "junho",
    mes_usual_pais: 4, mes_p75_pais: 5, redes: [{ rede: "estadual", n_escolas: 1, valor: 200 }, { rede: "municipal", n_escolas: 1, valor: 300 }] }],
    fonte: { nome: "CGU (PDDE)", data_carga: "2026-12-01" }, metodo: "uex-escola-v2" },
  execucao: { anos: [{ exercicio: 2026, bimestre: 4 }, { exercicio: 2025, bimestre: 6 }], fonte: { nome: "SICONFI" },
    execucao: { exercicio: 2025, bimestre: 6, fechado: true, tem_pago: true, simplificado: false, dt_snapshot: "2026-12-02",
      total: linha(0, "Educação", 1000, 900, 850, 800), subfuncoes: [linha(366, "Educação de Jovens e Adultos", 100, 0, 0, 0, "nula")],
      alertas: [{ subfuncao: 366, nome: "Educação de Jovens e Adultos", tipo: "nula", texto: "dotação sem nenhum empenho no exercício" }],
      metodo: "execucao-v1", limite_pago: 70, aviso: "É a execução declarada pelo ente ao Tesouro Nacional (SICONFI), não a auditoria." } },
  minimos: { estado: "carregado", texto: null, fundeb_folha: { parte_70: 84.2, estimada: false, ano_receita: 2025 },
    minimos: { exercicio: 2025, bimestre: 6, fechado: true, simplificado: false, dt_snapshot: "2026-12-02", algum_declarado: true,
      indicadores: [
        { indicador: "mde", nome: "Manutenção e desenvolvimento do ensino (MDE)", minimo_legal: 25, base: "das receitas de impostos", pct_aplicado: 27.4, declarado: true, alerta: null },
        { indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", minimo_legal: 70, base: "do Fundeb", pct_aplicado: 65, declarado: true, alerta: "abaixo" },
        { indicador: "vaat_infantil", nome: "Complementação VAAT na educação infantil", minimo_legal: 50, base: "da complementação VAAT", pct_aplicado: null, declarado: false, alerta: null },
        { indicador: "vaat_capital", nome: "Complementação VAAT em despesas de capital", minimo_legal: 15, base: "da complementação VAAT", pct_aplicado: null, declarado: false, alerta: null },
      ],
      alertas: [{ indicador: "fundeb_70", nome: "Fundeb na remuneração dos profissionais da educação", texto: "declarou 65% do Fundeb, abaixo do mínimo legal de 70%" }],
      metodo: "minimos-v1", aviso: "É o que o ente declarou ao Tesouro (SICONFI, RREO Anexo 14). Não é a verificação legal; vale o julgamento do tribunal de contas.",
      fonte: { nome: "SICONFI: RREO Anexo 14" } } },
  folha: { ano: 2026, meses: 8, total: 163254335, fundeb_70: 137506277, profissionais: 6880, data_carga: "2026-11-24", fonte: { nome: "SIOPE (FNDE)" } },
};
const VAZIO = {
  municipio: { codigo_ibge: "1100015", nome: "Vila Sem Dado", uf: "RO" }, aviso: "Só dados públicos.",
  repasses: { linhas: [], fonte: { nome: "CGU", data_carga: null } }, pdde: { anos: [], fonte: { nome: "CGU" }, metodo: "x" },
  execucao: { anos: [], execucao: null, fonte: { nome: "SICONFI" } },
  minimos: { estado: "nao_carregado", texto: "Os mínimos legais declarados pelo município não estão carregados no EduMaps para este município.", minimos: null, fundeb_folha: null }, folha: null,
};

describe("MunicipioDinheiroPage (#722)", () => {
  beforeEach(() => vi.clearAllMocks());
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("as cinco seções, com fonte e data, e os alertas da execução", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    mocks.getCityDinheiro.mockResolvedValue(COMPLETO);
    render(MunicipioDinheiroPage);
    expect(await screen.findByRole("heading", { name: "O dinheiro da educação em Taubaté (SP)" })).toBeInTheDocument();
    expect(mocks.getCityDinheiro).toHaveBeenCalledWith("3554102", null, null);
    const rep = screen.getByRole("table", { name: "Repasses federais por programa e ano" });
    expect(rep).toHaveTextContent("Complementação da União ao Fundeb");   // #744
    expect(screen.getByTestId("nota-pdde")).toHaveTextContent(/municipais e estaduais/);   // #748
    expect(screen.getByText(/Carga de 02\/12\/2026/)).toBeInTheDocument();
    const pdde = screen.getByRole("table", { name: "PDDE por rede e ano" });
    expect(pdde).toHaveTextContent("junho");
    expect(pdde).toHaveTextContent("no país: abril");
    expect(screen.getByRole("list", { name: /Alertas da execução/ })).toHaveTextContent("Execução nula");
    const min = screen.getByRole("table", { name: "Mínimos legais da educação de Taubaté (SP)" });
    expect(min).toHaveTextContent("27,4%");
    expect(min).toHaveTextContent("não declarado");
    expect(screen.getByRole("list", { name: /Alertas dos mínimos/ })).toHaveTextContent("abaixo do mínimo legal de 70%");
    expect(screen.getByText(/84,2%/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /folha da rede em detalhe/ })).toHaveAttribute("href", "/municipio/financeiro?codigo_ibge=3554102");
    expect(screen.queryByText(/plano de gestão/i)).not.toBeInTheDocument();
    expect(screen.getByText(/Amazônia Legal \(IBGE 2024\)/)).toBeInTheDocument();
    const rp = screen.getByTestId("repasse-por-aluno");
    expect(rp).toHaveTextContent(/R\$\s*450,00/);
    expect(rp).toHaveTextContent(/mediana das 30 redes do mesmo porte em SP/);
  });

  it("o município sem dado abre com a mesma estrutura e diz o que falta", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=1100015");
    mocks.getCityDinheiro.mockResolvedValue(VAZIO);
    render(MunicipioDinheiroPage);
    await screen.findByRole("heading", { name: /Vila Sem Dado/ });
    for (const n of [1, 2, 3, 4, 5]) expect(screen.getByRole("heading", { name: new RegExp(`^${n}\\. `) })).toBeInTheDocument();
    expect(screen.getByText(/Sem repasse federal da educação carregado/)).toBeInTheDocument();
    expect(screen.getByText(/Sem repasse do PDDE carregado/)).toBeInTheDocument();
    expect(screen.getByText(/Sem a execução do orçamento da educação carregada/)).toBeInTheDocument();
    expect(screen.getByText(/Sem a folha da rede municipal carregada/)).toBeInTheDocument();
    expect(screen.getByText(/não estão carregados no EduMaps para este município/)).toBeInTheDocument();
    expect(screen.queryByText(/R\$\s*0,00/)).not.toBeInTheDocument();
    expect(screen.queryByText(/Amazônia Legal/)).not.toBeInTheDocument();
    expect(screen.queryByTestId("repasse-por-aluno")).not.toBeInTheDocument();
  });

  it("o exercício vai ao endereço e o CSV usa o mesmo", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    mocks.getCityDinheiro.mockResolvedValue(COMPLETO);
    mocks.baixarCityDinheiroCsv.mockResolvedValue("x.csv");
    render(MunicipioDinheiroPage);
    const sel = await screen.findByLabelText("Exercício");
    await fireEvent.change(sel, { target: { value: "2026" } });
    expect(mocks.getCityDinheiro).toHaveBeenLastCalledWith("3554102", "2026", null);
    expect(window.location.search).toContain("ano_execucao=2026");
    await fireEvent.click(screen.getByRole("button", { name: "Baixar CSV" }));
    expect(mocks.baixarCityDinheiroCsv).toHaveBeenCalledWith("3554102", "2026", null);
  });

  it("sem código ou município inexistente: a mensagem", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro");
    render(MunicipioDinheiroPage);
    expect(await screen.findByRole("alert")).toHaveTextContent(/Código IBGE do município não informado/);
  });

  it("404: município não encontrado", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=9999999");
    mocks.getCityDinheiro.mockRejectedValue(new ApiError("Município não encontrado", { status: 404 }));
    render(MunicipioDinheiroPage);
    expect(await screen.findByRole("alert")).toHaveTextContent("Município não encontrado.");
  });

  it("#749: o ano sem registro entre dois anos com o programa", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO, repasses: { ...COMPLETO.repasses, linhas: [
      { ano: 2023, programa: "PNAE", valor: 7571681.8 }, { ano: 2025, programa: "PNAE", valor: 5973941.1 }, { ano: 2024, programa: "PNATE", valor: 86438.16 }],
      lacunas: [{ ano: 2024, programa: "PNAE" }] } });
    render(MunicipioDinheiroPage);
    const t = await screen.findByRole("table", { name: "Repasses federais por programa e ano" });
    expect(within(t).getAllByTestId("lacuna")).toHaveLength(1);
    expect(screen.getByText(/A causa mais comum é a suspensão do repasse pelo FNDE/)).toBeInTheDocument();
  });

  it("#1071: o ano aberto diz até que mês vão os repasses; o completo, nada", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO, repasses: { ...COMPLETO.repasses, linhas: [
      { ano: 2025, programa: "PNAE", valor: 10 }, { ano: 2026, programa: "PNAE", valor: 9 }],
      cobertura: [{ ano: 2025, ate_mes: 12, completo: true, mes_parcial: false },
                  { ano: 2026, ate_mes: 12, completo: false, mes_parcial: true }] } });
    render(MunicipioDinheiroPage);
    const t = await screen.findByRole("table", { name: "Repasses federais por programa e ano" });
    const ate = within(t).getAllByTestId("repasse-ate");
    expect(ate).toHaveLength(1);
    expect(ate[0]).toHaveTextContent("até dezembro, parcial");
    expect(within(t).getByRole("columnheader", { name: /2026/ })).toHaveTextContent("até dezembro, parcial");
  });

  it("#1075: o PDDE por rede marca o ano aberto com o mês dos repasses", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    const ano = (n) => ({ ano: n, total_uex: 10, n_uex: 1, redes: [], sem_escola_ligada: 0 });
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO,
      repasses: { ...COMPLETO.repasses, cobertura: [{ ano: 2025, ate_mes: 12, completo: true, mes_parcial: false },
                                                    { ano: 2026, ate_mes: 11, completo: false, mes_parcial: false }] },
      pdde: { ...COMPLETO.pdde, anos: [ano(2026), ano(2025)] } });
    render(MunicipioDinheiroPage);
    const t = await screen.findByRole("table", { name: "PDDE por rede e ano" });
    const ate = within(t).getAllByTestId("pdde-ate");
    expect(ate).toHaveLength(1);
    expect(within(t).getByRole("rowheader", { name: /2026/ })).toHaveTextContent("até novembro");
  });

  it("#779: a pendência da prefeitura no FNDE, com a lista das escolas", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=1200435");
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO, pdde: { ...COMPLETO.pdde, fnde: {
      escolas: 47, com_dado: 47, com_pendencia_eex: 47, com_pendencia_uex: 7, exercicios: [2025],
      escolas_com_pendencia: [{ cod_inep: 12007021, nome: "ESC ANTONIA FERNANDES DE MOURA", pendencia_uex: false, pendencia_eex: true, pendencia_exercicio: 2025 }],
      fonte: { nome: "FNDE, PDDE Info", data_carga: "2026-12-02" } } } });
    render(MunicipioDinheiroPage);
    expect(await screen.findByTestId("fnde-eex")).toHaveTextContent(/47 escola\(s\) municipal\(is\) com pendência de prestação de contas da prefeitura \(EEx\/EM\).*exercício 2025/);
    expect(screen.getByTestId("fnde-resumo")).toHaveTextContent("De 47 escola(s) municipal(is) com dado do FNDE: 47 com pendência da prefeitura (EEx/EM) e 7 com pendência da própria escola");
    expect(screen.getByText(/ESC ANTONIA FERNANDES DE MOURA/).closest("li")).toHaveTextContent("há pendência da rede (EEx/EM), exercício 2025");
  });

  it("#810: o exercício do PDDE retido vai ao endereço e recarrega", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=1200435");
    const fnde = (ex) => ({ escolas: 47, com_dado: 47, com_pendencia_eex: ex === 2025 ? 47 : 0, com_pendencia_uex: 0, exercicios: ex === 2025 ? [2025] : [],
      exercicio: ex, exercicios_disponiveis: [2025, 2024], escolas_com_pendencia: [], fonte: { nome: "FNDE, PDDE Info", data_carga: "2026-12-02" } });
    mocks.getCityDinheiro.mockResolvedValueOnce({ ...COMPLETO, pdde: { ...COMPLETO.pdde, fnde: fnde(2025) } })
      .mockResolvedValueOnce({ ...COMPLETO, pdde: { ...COMPLETO.pdde, fnde: fnde(2024) } });
    render(MunicipioDinheiroPage);
    const sel = await screen.findByTestId("fnde-exercicio");
    expect(screen.getByTestId("fnde-publico")).toHaveTextContent("no FNDE, exercício 2025");
    await fireEvent.change(sel, { target: { value: "2024" } });
    expect(mocks.getCityDinheiro).toHaveBeenLastCalledWith("1200435", null, "2024");
    expect(window.location.search).toContain("exercicio_pdde=2024");
    expect(await screen.findByText(/no FNDE, exercício 2024/)).toBeInTheDocument();
  });

  it("#788: o PDDE devido e o pago pelo dono da pendência, com o aviso", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=1200435");
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO, pdde: { ...COMPLETO.pdde, fnde: {
      escolas: 47, com_dado: 47, com_pendencia_eex: 47, com_pendencia_uex: 7, exercicios: [2025],
      escolas_com_pendencia: [{ cod_inep: 12007021, nome: "ESC ANTONIA FERNANDES DE MOURA", pendencia_uex: false, pendencia_eex: true, pendencia_exercicio: 2025, devido: 42350, pago: 0 }],
      retido: { exercicios: [2025], metodo: "pdde-retido-v1", aviso: "O FNDE não publica o motivo de cada pagamento retido.",
        linhas: [
          { dono: "sem", rotulo: "sem pendência", escolas: 0, devido: 0, pago: 0, sem_pagar: 0, escolas_sem_pagamento: 0 },
          { dono: "uex", rotulo: "pendência só da escola (UEx)", escolas: 0, devido: 0, pago: 0, sem_pagar: 0, escolas_sem_pagamento: 0 },
          { dono: "eex", rotulo: "pendência da prefeitura (EEx/EM)", escolas: 47, devido: 247072, pago: 0, sem_pagar: 247072, escolas_sem_pagamento: 47 },
        ] },
      fonte: { nome: "FNDE, PDDE Info", data_carga: "2026-12-02" } } } });
    render(MunicipioDinheiroPage);
    expect(await screen.findByTestId("fnde-eex-valor")).toHaveTextContent(/47 escola\(s\) com pendência da prefeitura: R\$\s*247\.072,00 devidos em 2025, nada pago\./);
    expect(screen.getByTestId("retido-eex")).toHaveTextContent(/47\s*R\$\s*247\.072,00\s*R\$\s*0,00\s*R\$\s*247\.072,00/);
    expect(screen.queryByTestId("retido-uex")).not.toBeInTheDocument();
    expect(screen.getByTestId("retido-aviso")).toHaveTextContent(/não publica o motivo.*pdde-retido-v1/);
    expect(screen.getByText(/ESC ANTONIA FERNANDES DE MOURA/).closest("li")).toHaveTextContent(/devido R\$\s*42\.350,00, pago R\$\s*0,00/);
  });

  it("#779: sem dado do PDDE Info, diz isso (nunca 0 pendências)", async () => {
    window.history.replaceState({}, "", "/municipio/dinheiro?codigo_ibge=3554102");
    mocks.getCityDinheiro.mockResolvedValue({ ...COMPLETO, pdde: { ...COMPLETO.pdde, fnde: {
      escolas: 10, com_dado: 0, com_pendencia_eex: 0, com_pendencia_uex: 0, exercicios: [], escolas_com_pendencia: [],
      fonte: { nome: "FNDE, PDDE Info", data_carga: null } } } });
    render(MunicipioDinheiroPage);
    expect(await screen.findByText("Sem dado do PDDE Info para as escolas municipais deste município.")).toBeInTheDocument();
    expect(screen.queryByTestId("fnde-eex")).not.toBeInTheDocument();
  });
});
