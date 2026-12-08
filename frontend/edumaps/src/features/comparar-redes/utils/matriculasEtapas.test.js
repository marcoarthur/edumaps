// #799 (DU-03): as etapas no bloco das matrículas da comparação de redes.
import { describe, it, expect } from "vitest";
import { redesNaEtapa, linhasMatriculas, textoResumoMatriculas, textoEtapasUf, tabelaMatriculas } from "./matriculasRedes.js";
import { MAT_ETAPAS } from "./matriculasRedes.fixture.js";

describe("as etapas nas matrículas das redes (#799)", () => {
  it("a rede numa etapa: de, ate e variação da etapa; o tamanho da rede para o filtro", () => {
    const [ilha] = redesNaEtapa(MAT_ETAPAS.redes, "pre_escola");
    expect([ilha.de, ilha.ate, ilha.variacao.pct, ilha.de_rede]).toEqual([500, 400, -20, 2260]);
    expect(redesNaEtapa(MAT_ETAPAS.redes, "total")).toBe(MAT_ETAPAS.redes);
  });

  it("o mínimo de mil alunos olha a rede inteira, não a etapa", () => {
    const l = linhasMatriculas(redesNaEtapa(MAT_ETAPAS.redes, "pre_escola"), { minAlunos: 1000 });
    expect(l.map((r) => r.municipio)).toEqual(["Ilha Solteira", "Porto Ferreira", "Nova"]);
    const p = linhasMatriculas(redesNaEtapa(MAT_ETAPAS.redes, "pre_escola"), { filtro: "perdeu10", minAlunos: 1000 });
    expect(p.map((r) => r.municipio)).toEqual(["Ilha Solteira"]);
  });

  it("o resumo numa etapa", () => {
    expect(textoResumoMatriculas(MAT_ETAPAS, "pre_escola")).toContain("perderam alunos na pré-escola de 2023 a 2025");
    expect(textoResumoMatriculas(MAT_ETAPAS)).toContain("2 de 4 redes municipais perderam alunos de 2023 a 2025");
  });

  it("a frase da UF por etapa destaca a que vai contra o total", () => {
    expect(textoEtapasUf(MAT_ETAPAS)).toBe(
      "A soma das redes caiu 2,4% de 2023 a 2025, mas os anos iniciais cresceram 1,4% e o ensino médio 1,2%; "
      + "caíram a creche (−3,6%), a pré-escola (−7,9%) e os anos finais (−1,7%).");
  });

  it("sem divergência, só lista as etapas", () => {
    const m = { ...MAT_ETAPAS, resumo: { ...MAT_ETAPAS.resumo, etapas: { creche: MAT_ETAPAS.resumo.etapas.creche, pre_escola: MAT_ETAPAS.resumo.etapas.pre_escola } } };
    expect(textoEtapasUf(m)).toBe("A soma das redes caiu 2,4% de 2023 a 2025. Por etapa: a creche (−3,6%) e a pré-escola (−7,9%).");
  });

  it("o CSV traz todas as etapas, qualquer que seja a da tela", () => {
    const linhas = linhasMatriculas(redesNaEtapa(MAT_ETAPAS.redes, "medio"), { minAlunos: 1000 });
    const t = tabelaMatriculas(MAT_ETAPAS, linhas, "SP");
    expect(t.cabecalho.slice(12, 16)).toEqual(["creche_2023", "creche_2025", "creche_variacao_alunos", "creche_variacao_pct"]);
    expect(t.cabecalho).toContain("medio_variacao_pct");
    const ilha = t.linhas.find((l) => l[2] === "Ilha Solteira");
    expect(ilha.slice(4, 8)).toEqual([2260, 1932, -328, -14.5]);
    expect(ilha.slice(16, 20)).toEqual([500, 400, -100, -20]);
  });
});
