// #789 (DT-02): os textos das outras redes do município.
import { describe, it, expect } from "vitest";
import { variacaoCurta, etapasDoMunicipio, resumoRedes } from "./matriculasRedes.js";
import { OUTRAS, v } from "./matriculasRedes.fixture.js";


describe("matriculasRedes (#789)", () => {
  it("a variação curta, com as regras da série", () => {
    expect(variacaoCurta(v(-651, -4.1))).toBe("-4,1%");
    expect(variacaoCurta(v(91, 0.5))).toBe("+0,5%");
    expect(variacaoCurta(v(8, null))).toBe("+8 aluno(s)");
    expect(variacaoCurta(null, "sem_edicao_anterior")).toBe("sem a edição anterior");
  });

  it("as etapas do seletor vêm do total do município", () => {
    expect(etapasDoMunicipio(OUTRAS).map((e) => e.etapa)).toEqual(["total", "anos_iniciais"]);
    expect(etapasDoMunicipio({ redes: [] })).toEqual([]);
  });

  it("a frase: cada rede, e a que não oferece a etapa fica de fora", () => {
    expect(resumoRedes(OUTRAS, "total")).toBe(
      "Em Taubaté, de 2023 a 2025, em Educação básica (total): rede municipal -4,4%, rede estadual -14,6%, escolas privadas +0,5%; o município -5%.");
    expect(resumoRedes(OUTRAS, "anos_iniciais")).toBe(
      "Em Taubaté, de 2023 a 2025, em Anos iniciais: rede municipal -4,1%, rede estadual sem a edição anterior; o município -2,9%.");
  });
});
