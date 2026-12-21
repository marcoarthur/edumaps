// #1030: a conferência do Censo (funções puras).
import { describe, it, expect } from "vitest";
import { dataReferencia, numero, diferenca, variacao, temOuNao, respostaEscola, respostaRede } from "./conferencia.js";

const REF = { ano: 2027, data_referencia: "2027-05-26" };

describe("conferencia", () => {
  it("formata a data de referência, números e diferenças", () => {
    expect(dataReferencia("2027-05-26")).toBe("quarta, 26 de maio de 2027");
    expect(numero(1234)).toBe("1.234");
    expect(numero(null)).toBe("—");
    expect(diferenca(-50)).toBe("−50");
    expect(diferenca(3)).toBe("+3");
    expect(diferenca(0)).toBe("0");
    expect(variacao(-25)).toBe("(−25%)");
    expect(variacao(null)).toBe("");
    expect(temOuNao(1)).toBe("Tem");
    expect(temOuNao(0)).toBe("Não tem");
    expect(temOuNao(null)).toBe("—");
  });

  it("a frase da escola com avisos, sem aviso e sem dados", () => {
    const base = { atual: 2025, anterior: 2024, tem_anterior: 1, sem_dados: 0, proximo_censo: REF };
    const r = respostaEscola({ ...base, avisos: [{ texto: "A matrícula total caiu." }, { texto: "Água potável: sumiu." }] });
    expect(r.frase).toBe("2 mudanças fortes de 2024 para 2025 para conferir antes do Educacenso:");
    expect(r.itens.map((i) => i.nivel)).toEqual(["acao", "acao", "info"]);
    expect(r.itens[2].texto).toBe("Data de referência do Censo 2027: quarta, 26 de maio de 2027.");
    expect(respostaEscola({ ...base, avisos: [] }).frase).toBe("Nenhuma mudança forte de 2024 para 2025.");
    expect(respostaEscola({ ...base, sem_dados: 1, avisos: [] }).frase).toBe("A escola não aparece no Censo 2025 publicado pelo INEP.");
    expect(respostaEscola({ ...base, tem_anterior: 0, avisos: [] }).frase).toBe("Não há o Censo 2024 da escola para comparar.");
  });

  it("a frase da rede", () => {
    const base = { atual: 2025, anterior: 2024, escolas_com_dados: 40, proximo_censo: REF };
    expect(respostaRede({ ...base, escolas: [{}, {}, {}] }).frase).toBe("3 de 40 escolas da rede tiveram mudança forte de 2024 para 2025.");
    expect(respostaRede({ ...base, escolas: [{}] }).frase).toBe("1 de 40 escolas da rede teve mudança forte de 2024 para 2025.");
    expect(respostaRede({ ...base, escolas: [] }).frase).toBe("Nenhuma escola da rede teve mudança forte de 2024 para 2025.");
  });
});
