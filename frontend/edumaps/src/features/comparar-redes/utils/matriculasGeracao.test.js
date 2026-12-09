// #808 (DV-02): a geração (crianças da idade) ao lado das redes na
// comparação, na creche e na pré: as colunas, o filtro, a frase e o CSV.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import MatriculasRedes from "../components/MatriculasRedes.svelte";
import { MAT_ETAPAS } from "./matriculasRedes.fixture.js";
import { textoGeracaoUf, filtrosDa, linhasMatriculas, redesNaEtapa, tabelaMatriculas, textoPp } from "./matriculasRedes.js";

vi.mock("@/features/ranking-recorte/utils/formato.js", async (orig) => ({ ...(await orig()), baixarCsv: vi.fn() }));

const v = (n, pct) => ({ de: 2023, ate: 2025, n, pct });
const ger = (de, ate, pct) => ({ de, ate, variacao: v(ate - de, pct) });
// Ilha Solteira: a pré −20% na rede, a geração −5%: −15 p.p.; Porto Ferreira: −5,6% e −8%: +2,4 p.p.
const GERA = [
  { pre_escola: { geracao: ger(1000, 950, -5), alem_geracao_pp: -15 }, creche: { geracao: ger(2000, 1900, -5), alem_geracao_pp: 15 } },
  { pre_escola: { geracao: ger(2000, 1840, -8), alem_geracao_pp: 2.4 }, creche: { geracao: ger(4000, 3700, -7.5), alem_geracao_pp: 17.5 } },
  {}, {},
];
const M = {
  ...MAT_ETAPAS,
  nascidos: { fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.", alem_pp: 5 },
  resumo: { ...MAT_ETAPAS.resumo, etapas: { ...MAT_ETAPAS.resumo.etapas,
    pre_escola: { ...MAT_ETAPAS.resumo.etapas.pre_escola, geracao: v(-98346, -8.1), alem_geracao: { redes: 398, perdem: 45, pp: 5, min_alunos: 1000 } } } },
  redes: MAT_ETAPAS.redes.map((r, i) => ({ ...r, etapas: Object.fromEntries(Object.entries(r.etapas).map(([k, e]) => [k, { ...e, ...(GERA[i][k] ?? {}) }])) })),
};

describe("a geração ao lado das redes (#808)", () => {
  it("a frase da UF na pré, com a contagem; fora da creche e da pré, nada", () => {
    expect(textoGeracaoUf(M, "pre_escola", "SP")).toBe(
      "Na pré-escola, as redes municipais de SP perdem 7,9%, e as crianças da idade caíram 8,1%. 45 das 398 redes com 1.000 alunos ou mais perdem mais de 5 pontos além da geração.");
    expect(textoGeracaoUf(M, "anos_iniciais", "SP")).toBe("");
    expect(textoGeracaoUf({ ...M, nascidos: undefined }, "pre_escola", "SP")).toBe("");
    expect(textoGeracaoUf(M, "creche", "SP")).toBe("");   // sem a geração somada da creche no resumo
  });

  it("o filtro só na creche e na pré; perde mais de 5 pontos além da geração", () => {
    expect(filtrosDa(M, "pre_escola").map((f) => f.id)).toContain("alem_geracao");
    expect(filtrosDa(M, "medio").map((f) => f.id)).not.toContain("alem_geracao");
    const l = linhasMatriculas(redesNaEtapa(M.redes, "pre_escola"), { filtro: "alem_geracao" });
    expect(l.map((r) => r.municipio)).toEqual(["Ilha Solteira"]);
    expect(textoPp(-8.6)).toBe("−8,6 p.p.");
    expect(textoPp(null)).toBe("—");
  });

  it("o CSV ganha as crianças da idade e a diferença", () => {
    const t = tabelaMatriculas(M, redesNaEtapa(M.redes, "pre_escola"), "SP");
    const i = t.cabecalho.indexOf("pre_escola_alem_geracao_pp");
    expect(i).toBeGreaterThan(0);
    expect(t.cabecalho).toContain("creche_criancas_idade_variacao_pct");
    expect(t.linhas[0][i]).toBe(-15);
    expect(t.linhas.at(-1)[0]).toMatch(/Crianças da idade: SINASC/);
  });

  it("no bloco: as colunas e a frase na pré, o filtro e a volta ao total", async () => {
    render(MatriculasRedes, { matriculas: M, uf: "SP" });
    expect(screen.queryByText("Crianças da idade")).toBeNull();
    await userEvent.click(screen.getByTestId("etapa-matriculas-pre_escola"));
    expect(screen.getByTestId("matriculas-geracao-uf")).toHaveTextContent("as crianças da idade caíram 8,1%");
    expect(screen.getByRole("button", { name: "Além da geração" })).toBeInTheDocument();
    const ilha = screen.getByTestId("mat-rede-3520608");
    expect(ilha.querySelector('[data-testid="geracao"]')).toHaveTextContent("-5%");
    expect(ilha.querySelector('[data-testid="alem-geracao"]')).toHaveTextContent("−15 p.p.");
    expect(screen.getByTestId("matriculas-geracao-aviso")).toHaveTextContent("o nascido vivo não é o morador de hoje.");
    await userEvent.selectOptions(screen.getByTestId("filtro-matriculas"), "alem_geracao");
    expect(screen.getByTestId("matriculas-redes-n")).toHaveTextContent("1 rede na lista.");
    await userEvent.click(screen.getByTestId("etapa-matriculas-total"));
    expect(screen.getByTestId("filtro-matriculas")).toHaveValue("todas");
    expect(screen.queryByTestId("matriculas-geracao-aviso")).toBeNull();
  });
});
