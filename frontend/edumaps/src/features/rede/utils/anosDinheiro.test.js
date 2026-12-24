import { describe, it, expect } from "vitest";
import { coberturaRepasse, anosDinheiro, textoAnosDinheiro, anoRepasse } from "./anosDinheiro.js";

// #1056 (AR-03): os anos do dinheiro no cabeçalho do documento do conselho.
describe("anosDinheiro", () => {
  const dinheiro = { totais: [
    { linhas: [{ ano: 2024, programa: "PNAE" }, { ano: 2025, programa: "PNAE" }] },
    { linhas: [{ ano: 2025, programa: "PDDE" }] },
  ] };
  const execucao = { execucao: [
    { ente: "m", execucao: { exercicio: 2025, fechado: true } },
    { ente: "e", execucao: { exercicio: 2026, fechado: false, bimestre: 5 } },
    { ente: "x", execucao: null },
  ] };

  it("junta os anos de cada bloco, sem repetir", () => {
    expect(anosDinheiro(dinheiro, execucao, { ano: 2025 })).toEqual({
      repasses: [2025], ate: {}, execucao: ["2025 (fechada)", "2026 (até o 5º bimestre)"], pdde: 2025, ano: null,
    });
  });

  it("a frase do cabeçalho", () => {
    expect(textoAnosDinheiro(anosDinheiro(dinheiro, execucao, { ano: 2025 }))).toBe(
      "O dinheiro, no último ano com dado: os repasses de 2025; a execução de 2025 (fechada) e 2026 (até o 5º bimestre); o PDDE de 2025.",
    );
    expect(textoAnosDinheiro({ repasses: [2025], execucao: [], pdde: null })).toBe("O dinheiro, no último ano com dado: os repasses de 2025.");
  });

  it("#1060: os repasses no ano de referência quando há linha dele; senão, o último", () => {
    expect(anoRepasse(dinheiro.totais[0], 2024)).toBe(2024);
    expect(anoRepasse(dinheiro.totais[1], 2024)).toBe(2025);
    expect(anoRepasse(dinheiro.totais[0], null)).toBe(2025);
    expect(anoRepasse({ linhas: [] }, 2024)).toBeUndefined();
    expect(anosDinheiro(dinheiro, null, null, 2024).repasses).toEqual([2025, 2024]);
    // a frase diz se o dinheiro é do ano de referência
    expect(textoAnosDinheiro({ repasses: [2024], execucao: ["2024 (fechada)"], pdde: 2024, ano: 2024 })).toBe(
      "O dinheiro também é de 2024: os repasses de 2024; a execução de 2024 (fechada); o PDDE de 2024.");
    expect(textoAnosDinheiro({ repasses: [2025], execucao: [], pdde: 2025, ano: 2026 })).toBe(
      "O dinheiro, de 2026 quando já há dado; senão, do último ano com dado: os repasses de 2025; o PDDE de 2025.");
  });

  it("#1067: o ano aberto dos repasses diz até que mês vai", () => {
    const t = {
      linhas: [{ ano: 2025, programa: "PNAE", valor: 1 }, { ano: 2026, programa: "PNAE", valor: 1 }],
      cobertura: [
        { ano: 2025, ate_mes: 12, completo: true, mes_parcial: false },
        { ano: 2026, ate_mes: 12, completo: false, mes_parcial: true },
      ],
    };
    expect(coberturaRepasse(t, 2025)).toBeNull();
    expect(coberturaRepasse(t, 2026)).toBe("até dezembro, parcial");
    expect(coberturaRepasse({ cobertura: [{ ano: 2027, ate_mes: 4, completo: false, mes_parcial: false }] }, 2027)).toBe("até abril");
    expect(coberturaRepasse({ linhas: [] }, 2026)).toBeNull();   // resposta antiga, sem a cobertura
    const a = anosDinheiro({ totais: [t] }, null, null, 2026);
    expect(a.ate).toEqual({ 2026: "até dezembro, parcial" });
    expect(textoAnosDinheiro(a)).toBe("O dinheiro também é de 2026: os repasses de 2026 (até dezembro, parcial).");
    expect(textoAnosDinheiro(anosDinheiro({ totais: [t] }, null, null, 2025))).toBe("O dinheiro também é de 2025: os repasses de 2025.");
  });

  it("blocos que falharam (null) ou sem dado: sem frase", () => {
    expect(anosDinheiro(null, null, null)).toEqual({ repasses: [], ate: {}, execucao: [], pdde: null, ano: null });
    expect(textoAnosDinheiro(anosDinheiro(null, null, null))).toBeNull();
    expect(textoAnosDinheiro(anosDinheiro({ totais: [{ linhas: [] }] }, null, null))).toBeNull();
  });
});
