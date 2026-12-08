// #798 (DU-02): os textos das escolas públicas vizinhas.
import { describe, it, expect } from "vitest";
import { etapaPadrao, resumoVizinhas, textoVizinha, textoDistancia, vizinhasNaEtapa } from "./matriculasVizinhas.js";
import { VIZINHAS } from "./matriculasVizinhas.fixture.js";

describe("matriculasVizinhas (#798)", () => {
  it("a etapa de partida é a que a escola mais perdeu", () => {
    expect(etapaPadrao(VIZINHAS)).toBe("pre_escola");
    const semPerda = { etapas: VIZINHAS.etapas.map((e) => (e.etapa === "pre_escola" ? { ...e, escola: null } : e)) };
    expect(etapaPadrao(semPerda)).toBe("creche");
    expect(etapaPadrao({ etapas: [] })).toBe("total");
  });

  it("a frase da etapa", () => {
    expect(resumoVizinhas(VIZINHAS, "pre_escola")).toBe(
      "Na pré-escola, de 2023 a 2025, a escola perdeu 34 aluno(s) (-25,6%). Nas 4 escolas públicas vizinhas a até 1 km com a etapa, "
      + "as que ganharam somam +45 (2 escolas) e as que perderam somam −73 (2 escolas).");
    expect(resumoVizinhas(VIZINHAS, "creche")).toBe(
      "Na creche, de 2023 a 2025, a escola ganhou 26 aluno(s) (+25%). A única escola pública vizinha a até 1 km com a etapa perdeu 43.");
    expect(resumoVizinhas(VIZINHAS, "medio")).toMatch(/^No ensino médio, de 2023 a 2025, a escola não tem a etapa\. A única .* ganhou 30\.$/);
    expect(resumoVizinhas({ ...VIZINHAS, raio_m: 500, etapas: [{ etapa: "creche", rotulo: "Creche", escolas: 0, escola: VIZINHAS.etapas[1].escola }] }, "creche"))
      .toMatch(/Nenhuma escola pública vizinha a até 500 m tem a etapa\.$/);
  });

  it("a variação de cada vizinha, a distância e a lista da etapa", () => {
    expect(textoVizinha(VIZINHAS.escolas[0].etapas.pre_escola)).toBe("fechou (−40)");
    expect(textoVizinha(VIZINHAS.escolas[2].etapas.pre_escola)).toBe("abriu (+29)");
    expect(textoVizinha(VIZINHAS.escolas[1].etapas.pre_escola)).toBe("+16 (+15,4%)");
    expect(textoVizinha({ de: 10, ate: 20, n: 10, variacao: { n: 10, pct: null } })).toBe("+10");
    expect(textoDistancia(530)).toBe("530 m");
    expect(textoDistancia(1420)).toBe("1,4 km");
    expect(vizinhasNaEtapa(VIZINHAS, "pre_escola").map((x) => x.nome)).toEqual(["EMEI Fechou", "EMEI Dolores", "EMEI Nova", "EMEI Carmelita"]);
  });
});
