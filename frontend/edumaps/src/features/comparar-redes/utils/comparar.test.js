// src/features/comparar-redes/utils/comparar.test.js
import { describe, it, expect } from "vitest";
import { avisos, ordenar, resumo, raio, endereco, anoCompleto, idebDa, textoParcial } from "./comparar.js";

const R = (o) => ({ codigo_ibge: "1", municipio: "X", meses: 12, meses_incompletos: [], fundeb_parte_70: 70, ...o });

describe("comparar redes (#648)", () => {
  it("os avisos de comparação", () => {
    expect(avisos(R({}))).toEqual([]);
    expect(avisos(R({ meses: 5, meses_incompletos: [9, 10], comparavel_ano_anterior: false, fundeb_parte_70: null })))
      .toEqual(["5 de 12 meses por escola", "pela metade: set, out", "declaração mudou no ano", "sem DCA do Fundeb no ano"]);
  });

  it("ano completo: 12 meses e nenhum pela metade", () => {
    expect(anoCompleto(R({}))).toBe(true);
    expect(anoCompleto(R({ meses_incompletos: [3] }))).toBe(false);
    expect(anoCompleto(R({ meses: 11 }))).toBe(false);
  });

  it("ordena com os vazios no fim, nos dois sentidos", () => {
    const l = [R({ codigo_ibge: "a", folha_por_aluno: 5 }), R({ codigo_ibge: "b", folha_por_aluno: null }), R({ codigo_ibge: "c", folha_por_aluno: 9 })];
    expect(ordenar(l, "folha_por_aluno", "desc").map((r) => r.codigo_ibge)).toEqual(["c", "a", "b"]);
    expect(ordenar(l, "folha_por_aluno", "asc").map((r) => r.codigo_ibge)).toEqual(["a", "c", "b"]);
    const m = [R({ municipio: "Sinop" }), R({ municipio: "Cáceres" }), R({ municipio: "Cuiabá" })];
    expect(ordenar(m, "municipio", "asc").map((r) => r.municipio)).toEqual(["Cáceres", "Cuiabá", "Sinop"]);
    const i = [R({ codigo_ibge: "a", ideb: { anos_iniciais: { ideb: 5.1 } } }), R({ codigo_ibge: "b", ideb: { anos_iniciais: { ideb: 6.5 } } })];
    expect(ordenar(i, "anos_iniciais").map((r) => r.codigo_ibge)).toEqual(["b", "a"]);
    expect(idebDa(i[0], "anos_finais")).toBeNull();
  });

  it("o resumo: a faixa e as redes com o ano pela metade", () => {
    const d = { redes: [
      R({ municipio: "Cuiabá", folha_por_aluno: 8239 }),
      R({ municipio: "Rondonópolis", folha_por_aluno: 5427, meses: 5 }),
      R({ municipio: "Sinop", folha_por_aluno: 8204, meses_incompletos: [2] }),
    ] };
    expect(resumo(d)).toBe("Entre as 3 redes com folha, a folha por aluno vai de R$ 5.427 (Rondonópolis) a R$ 8.239 (Cuiabá), "
      + "1,5 vez a menor. 2 têm mês faltando ou pela metade no ano: nelas, a folha por aluno fica abaixo da real.");
    expect(resumo({ redes: [R({ folha_por_aluno: 1 })] })).toBe("");
  });

  it("#650: a declaração parcial provável e a nota do Fundeb nos avisos", () => {
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf", n: 141 };
    expect(textoParcial(p)).toBe("declaração parcial provável: 109,1 alunos por profissional do magistério (15 para 1.637 alunos; mediana da UF: 12,6)");
    expect(avisos(R({ declaracao_parcial: p, fundeb_nota: "abaixo_50" }))).toEqual([textoParcial(p),
      "Fundeb na folha abaixo de 50%: confira no painel da rede"]);
    expect(avisos(R({ fundeb_nota: "acima_100" }))).toEqual(["Fundeb na folha acima de 100%: pode ser saldo do ano anterior ou erro de declaração"]);
    expect(textoParcial({ ...p, base: "fixo" })).toContain("corte fixo: 30");
  });

  it("#650: a declaração parcial fica fora da faixa, e a frase diz", () => {
    const p = { razao: 109.1, matriculas: 1637, magisterio: 15, mediana: 12.6, limite: 31.4, base: "uf" };
    const d = { redes: [
      R({ municipio: "Cuiabá", folha_por_aluno: 8239 }),
      R({ municipio: "Sinop", folha_por_aluno: 8204 }),
      R({ municipio: "Rosário Oeste", folha_por_aluno: 1611, declaracao_parcial: p }),
      R({ municipio: "Jangada", folha_por_aluno: 5087, declaracao_parcial: p }),
    ] };
    expect(resumo(d)).toBe("Entre as 2 redes com folha, a folha por aluno vai de R$ 8.204 (Sinop) a R$ 8.239 (Cuiabá), 1,0 vez a menor."
      + " Rosário Oeste e Jangada ficam fora da faixa: declaração parcial provável (poucos profissionais do magistério para o tamanho da rede).");
  });

  it("o raio pela matrícula e o endereço", () => {
    expect(raio(100, 100)).toBe(14);
    expect(raio(25, 100)).toBe(9);
    expect(raio(0, 100)).toBe(4);
    expect(endereco({ uf: "MT", ano: 2025, porte: "", etapa: "anos_iniciais" })).toBe("/municipio/comparar-redes?uf=MT&ano=2025");
    expect(endereco({ uf: "MT", ano: null, porte: "100_500mil", etapa: "anos_finais" }))
      .toBe("/municipio/comparar-redes?uf=MT&porte=100_500mil&etapa=anos_finais");
  });
});
