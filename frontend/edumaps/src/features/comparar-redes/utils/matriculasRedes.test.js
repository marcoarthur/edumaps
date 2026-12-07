// #790 (DT-03): o filtro, a ordenação, a frase e o CSV das matrículas das redes.
import { describe, it, expect } from "vitest";
import { passa, linhasMatriculas, textoResumoMatriculas, tabelaMatriculas } from "./matriculasRedes.js";
import { MAT } from "./matriculasRedes.fixture.js";

const nomes = (l) => l.map((r) => r.municipio);

describe("matriculasRedes (#790)", () => {
  it("os filtros: perdeu, mais de 5% e 10%, ganhou; a base pequena fica fora dos %", () => {
    expect(nomes(linhasMatriculas(MAT.redes, { filtro: "perdeu" }))).toEqual(["Ilha Solteira", "Porto Ferreira"]);
    expect(nomes(linhasMatriculas(MAT.redes, { filtro: "perdeu5" }))).toEqual(["Ilha Solteira"]);
    expect(nomes(linhasMatriculas(MAT.redes, { filtro: "perdeu10" }))).toEqual(["Ilha Solteira"]);
    expect(nomes(linhasMatriculas(MAT.redes, { filtro: "ganhou" }))).toEqual(["Pequena"]);
    expect(passa(MAT.redes[2], "perdeu5")).toBe(false);
  });

  it("o mínimo de alunos usa a primeira edição (ou a última, na rede nova)", () => {
    expect(nomes(linhasMatriculas(MAT.redes, { minAlunos: 1000 }))).toEqual(["Ilha Solteira", "Porto Ferreira", "Nova"]);
  });

  it("ordena pela variação (quem mais perdeu primeiro) e pelo repasse, vazios no fim", () => {
    expect(nomes(linhasMatriculas(MAT.redes))).toEqual(["Ilha Solteira", "Porto Ferreira", "Nova", "Pequena"]);
    expect(nomes(linhasMatriculas(MAT.redes, { coluna: "repasse_por_aluno", sentido: "desc" }))).toEqual(["Ilha Solteira", "Nova", "Porto Ferreira", "Pequena"]);
  });

  it("a frase da UF", () => {
    expect(textoResumoMatriculas(MAT)).toBe(
      "2 de 4 redes municipais perderam alunos de 2023 a 2025 e 1 ganhou; a soma das redes -5,3%. 1 sem a edição anterior ou a atual.");
  });

  it("o CSV como está na tela, com a regra no rodapé", () => {
    const t = tabelaMatriculas(MAT, linhasMatriculas(MAT.redes), "SP");
    expect(t.cabecalho.slice(4, 8)).toEqual(["matriculas_2023", "matriculas_2025", "variacao_alunos", "variacao_pct"]);
    expect(t.linhas[0].slice(0, 8)).toEqual(["SP", "3520608", "Ilha Solteira", "20_50mil", 2260, 1932, -328, -14.5]);
    expect(t.linhas[2][9]).toBe("sem a edição anterior");
    expect(t.linhas.at(-1)[0]).toMatch(/a escola conta na rede e no município em que estava/);
  });
});
