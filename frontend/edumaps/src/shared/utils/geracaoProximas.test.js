// #807 (DV-01): as crianças das edições seguintes, que já nasceram, no painel
// da rede (outras redes do município) e no mercado (a geração da cidade).
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import { serieGeracao, textoProximas, textoProximasRedes, textoGeracao } from "./matriculasRedes.js";
import { OUTRAS, v } from "./matriculasRedes.fixture.js";
import MatriculasOutrasRedes from "../components/MatriculasOutrasRedes.svelte";
import GeracaoSerie from "../components/GeracaoSerie.svelte";

const anos = (a, b, c) => [{ ano: 2023, total: a }, { ano: 2024, total: b }, { ano: 2025, total: c }];
const PRE = {
  anos: anos(7939, 7800, 7295), variacao: v(-644, -8.1), preliminar: false,
  proximas: [{ ano: 2026, total: 6962 }, { ano: 2027, total: 6814 }, { ano: 2028, total: 6693 }, { ano: 2029, total: 6436, preliminar: true }],
  variacao_proximas: { de: 2025, ate: 2029, n: -859, pct: -11.8 },
};
const CRE = { anos: anos(14109, 13655, 13250), variacao: v(-859, -6.1), preliminar: true, proximas: [], proximas_motivo: "nascendo" };
const COM = {
  ...OUTRAS,
  redes: OUTRAS.redes.map((r) => (r.rede === "total"
    ? { ...r, etapas: [...r.etapas, { etapa: "pre_escola", rotulo: "Pré-escola", anos: [], variacao: v(-492, -6.3) },
                       { etapa: "creche", rotulo: "Creche", anos: [], variacao: v(-115, -1.6) }] }
    : r)),
  nascidos: { fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.", etapas: { pre_escola: PRE, creche: CRE } },
};

describe("as edições seguintes já nascidas (#807)", () => {
  it("a série junta as edições do Censo e as seguintes, marcadas", () => {
    const s = serieGeracao(PRE);
    expect(s.map((a) => a.ano)).toEqual([2023, 2024, 2025, 2026, 2027, 2028, 2029]);
    expect(s.filter((a) => a.futura).map((a) => a.ano)).toEqual([2026, 2027, 2028, 2029]);
    expect(serieGeracao(undefined)).toEqual([]);
  });

  it("a frase da pré, contra a última edição, com o preliminar", () => {
    expect(textoProximasRedes(COM, "pre_escola")).toBe(
      "As crianças da idade da pré-escola (4 e 5 anos) de 2029 já nasceram: 6.436 em Taubaté, -11,8% sobre as 7.295 da edição de 2025 (a de 2029 com dado preliminar).");
  });

  it("a creche ainda está nascendo; fora da creche e da pré, nada", () => {
    expect(textoProximasRedes(COM, "creche")).toBe(
      "A geração da creche dos próximos anos ainda está nascendo: a de 2026 inclui os bebês nascidos até março de 2026.");
    expect(textoProximas(PRE, "anos_iniciais", "X")).toBe("");
    expect(textoProximas({ anos: anos(1, 1, 1), proximas: [] }, "pre_escola", "X")).toBe("");
  });

  it("no bloco das outras redes: a frase e a série com os anos futuros", async () => {
    render(MatriculasOutrasRedes, { dados: COM });
    expect(screen.queryByTestId("outras-redes-proximas")).toBeNull();
    await userEvent.selectOptions(screen.getByTestId("outras-redes-etapa"), "pre_escola");
    expect(screen.getByTestId("outras-redes-proximas")).toHaveTextContent("de 2029 já nasceram: 6.436 em Taubaté");
    expect(screen.getByTestId("geracao-ano-2029")).toHaveTextContent("6.436");
    expect(screen.getByTestId("geracao-ano-2023")).toHaveTextContent("7.939");
    expect(screen.getByTestId("geracao-legenda")).toHaveTextContent("é a geração, não a matrícula prevista");
    await userEvent.selectOptions(screen.getByTestId("outras-redes-etapa"), "creche");
    expect(screen.getByTestId("outras-redes-proximas")).toHaveTextContent("ainda está nascendo");
    expect(screen.queryByTestId("geracao-ano-2026")).toBeNull();
  });

  it("o mercado: a frase da cidade e a série", () => {
    const g = { municipio: { codigo_ibge: 3549904, nome: "São José dos Campos" }, etapa: "pre_escola", ...PRE };
    expect(textoGeracao(g)).toBe("Crianças da idade da pré-escola (4 e 5 anos) nascidas em São José dos Campos: 7.939 na edição de 2023 e 7.295 na de 2025 (-8,1%).");
    expect(textoGeracao({ ...g, anos: [] })).toBe("");
    render(GeracaoSerie, { dados: g });
    expect(screen.getByTestId("geracao-serie")).toHaveTextContent("2029*†");
  });
});
