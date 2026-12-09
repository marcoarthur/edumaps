// #819 (DW-02): a geração até a última edição já nascida na comparação de
// redes: a coluna, o filtro, a frase da UF e o CSV (na pré; a creche nasce).
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import MatriculasRedes from "../components/MatriculasRedes.svelte";
import { MAT_ETAPAS } from "./matriculasRedes.fixture.js";
import { textoGeracaoFuturaUf, filtrosDa, linhasMatriculas, redesNaEtapa, tabelaMatriculas, temFutura } from "./matriculasRedes.js";

vi.mock("@/features/ranking-recorte/utils/formato.js", async (orig) => ({ ...(await orig()), baixarCsv: vi.fn() }));

const v = (n, pct, de = 2023, ate = 2025) => ({ de, ate, n, pct });
const fut = (de, ate, pct) => ({ de, ate, ano: 2029, variacao: v(ate - de, pct, 2025, 2029) });
// Ilha Solteira: a geração da pré −26,7% até 2029; Porto Ferreira −10%
const GERA = [
  { pre_escola: { geracao: { de: 1000, ate: 950, variacao: v(-50, -5), futura: fut(950, 696, -26.7) }, alem_geracao_pp: -15 },
    creche: { geracao: { de: 2000, ate: 1900, variacao: v(-100, -5), futura_motivo: "nascendo" }, alem_geracao_pp: 15 } },
  { pre_escola: { geracao: { de: 2000, ate: 1840, variacao: v(-160, -8), futura: fut(1840, 1656, -10) }, alem_geracao_pp: 2.4 },
    creche: { geracao: { de: 4000, ate: 3700, variacao: v(-300, -7.5), futura_motivo: "nascendo" }, alem_geracao_pp: 17.5 } },
  {}, {},
];
const M = {
  ...MAT_ETAPAS,
  nascidos: { fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.", alem_pp: 5 },
  resumo: { ...MAT_ETAPAS.resumo, etapas: { ...MAT_ETAPAS.resumo.etapas,
    pre_escola: { ...MAT_ETAPAS.resumo.etapas.pre_escola, geracao: v(-98346, -8.1), alem_geracao: { redes: 398, perdem: 45, pp: 5, min_alunos: 1000 },
      geracao_futura: v(-157949, -14.1, 2025, 2029), perde_futura: { redes: 398, perdem: 130, pct: 15, min_alunos: 1000, ano: 2029 } },
    creche: { ...MAT_ETAPAS.resumo.etapas.creche, geracao: v(-157949, -7.3), alem_geracao: { redes: 396, perdem: 65, pp: 5, min_alunos: 1000 } } } },
  redes: MAT_ETAPAS.redes.map((r, i) => ({ ...r, etapas: Object.fromEntries(Object.entries(r.etapas).map(([k, e]) => [k, { ...e, ...(GERA[i][k] ?? {}) }])) })),
};

describe("a geração até 2029 na comparação (#819)", () => {
  it("a frase da UF: a geração que já nasceu e a contagem; na creche, nada", () => {
    expect(textoGeracaoFuturaUf(M, "pre_escola", "SP")).toBe(
      "Até 2029, as crianças da idade da pré-escola em SP caem 14,1% (já nasceram). 130 das 398 redes com 1.000 alunos ou mais perdem 15% ou mais.");
    expect(textoGeracaoFuturaUf(M, "creche", "SP")).toBe("");
    expect(temFutura(M, "creche")).toBe(false);
  });

  it("o filtro só na pré; perde 15% ou mais", () => {
    expect(filtrosDa(M, "pre_escola").map((f) => f.id)).toContain("perde_futura");
    expect(filtrosDa(M, "creche").map((f) => f.id)).not.toContain("perde_futura");
    expect(linhasMatriculas(redesNaEtapa(M.redes, "pre_escola"), { filtro: "perde_futura" }).map((r) => r.municipio)).toEqual(["Ilha Solteira"]);
    expect(linhasMatriculas(redesNaEtapa(M.redes, "pre_escola"), { coluna: "futura", sentido: "asc" })[0].municipio).toBe("Ilha Solteira");
  });

  it("o CSV ganha as crianças de 2029 e a variação, só na pré", () => {
    const t = tabelaMatriculas(M, redesNaEtapa(M.redes, "pre_escola"), "SP");
    const i = t.cabecalho.indexOf("pre_escola_criancas_futura_pct");
    expect(i).toBeGreaterThan(0);
    expect(t.cabecalho).toContain("pre_escola_criancas_2029");
    expect(t.cabecalho).not.toContain("creche_criancas_futura_pct");
    expect(t.linhas[0][i]).toBe(-26.7);
  });

  it("no bloco: a coluna até 2029 na pré, \"ainda nascendo\" na creche, a frase e o filtro", async () => {
    render(MatriculasRedes, { matriculas: M, uf: "SP" });
    await userEvent.click(screen.getByTestId("etapa-matriculas-pre_escola"));
    expect(screen.getByRole("button", { name: "Crianças até 2029" })).toBeInTheDocument();
    expect(screen.getByTestId("matriculas-geracao-futura-uf")).toHaveTextContent("130 das 398 redes");
    expect(screen.getByTestId("mat-rede-3520608").querySelector('[data-testid="geracao-futura"]')).toHaveTextContent("-26,7%");
    await userEvent.selectOptions(screen.getByTestId("filtro-matriculas"), "perde_futura");
    expect(screen.getByTestId("matriculas-redes-n")).toHaveTextContent("1 rede na lista.");
    await userEvent.click(screen.getByTestId("etapa-matriculas-creche"));
    expect(screen.getByTestId("filtro-matriculas")).toHaveValue("todas");
    expect(screen.getByTestId("mat-rede-3520608").querySelector('[data-testid="geracao-futura"]')).toHaveTextContent("ainda nascendo");
    expect(screen.queryByTestId("matriculas-geracao-futura-uf")).toBeNull();
  });
});
