// src/features/inscricao/utils/markdownSimples.test.js
import { describe, it, expect } from "vitest";
import { markdownSimples, trechos } from "./markdownSimples.js";

describe("markdownSimples", () => {
  it("separa parágrafos, listas e títulos", () => {
    const blocos = markdownSimples("# Termo\n\nPrimeira linha\ncontinua.\n\n- um\n- **dois**\n\n1. a\n2. b");
    expect(blocos.map((b) => b.tipo)).toEqual(["h", "p", "ul", "ol"]);
    expect(blocos[1].trechos).toEqual([{ texto: "Primeira linha continua.", negrito: false }]);
    expect(blocos[2].itens[1]).toEqual([{ texto: "dois", negrito: true }]);
    expect(blocos[3].itens).toHaveLength(2);
  });

  it("marca negrito no meio do texto", () => {
    expect(trechos("a **b** c")).toEqual([
      { texto: "a ", negrito: false },
      { texto: "b", negrito: true },
      { texto: " c", negrito: false },
    ]);
  });

  it("mantém HTML como texto puro (sem interpretar)", () => {
    const [p] = markdownSimples("<img src=x onerror=alert(1)>");
    expect(p).toEqual({ tipo: "p", trechos: [{ texto: "<img src=x onerror=alert(1)>", negrito: false }] });
  });

  it("aceita texto vazio ou nulo", () => {
    expect(markdownSimples("")).toEqual([]);
    expect(markdownSimples(null)).toEqual([]);
  });

  // A resposta do Assistente que o developer viu sem renderização
  // (EMEF Adélia Chucri Neme, alunos com NEE).
  const RESPOSTA = [
    "Na escola **ADÉLIA CHUCRI NEME** (INEP: 35009604), em 2025:",
    "",
    "| Etapa do Ensino | Matrículas Totais | Alunos com NEE\\* | Proporção |",
    "|-----------------|------------------:|:---------------:|-----------|",
    "| Fundamental I e II (Fundamental) | 125 | 17 | 13,6% |",
    "| Infantil, Médio, EJA | 0 | 0 | — |",
    "",
    "\\* NEE = Necessidade Educacional Especial",
  ].join("\n");

  it("tabela GFM: cabeçalho, alinhamentos e linhas, sem juntar num parágrafo", () => {
    const b = markdownSimples(RESPOSTA);
    expect(b.map((x) => x.tipo)).toEqual(["p", "table", "p"]);
    const t = b[1];
    expect(t.cabecalho.map((c) => c.map((x) => x.texto).join(""))).toEqual(["Etapa do Ensino", "Matrículas Totais", "Alunos com NEE*", "Proporção"]);
    expect(t.alinhamentos).toEqual([null, "right", "center", null]);
    expect(t.linhas).toHaveLength(2);
    expect(t.linhas[0][1]).toEqual([{ texto: "125", negrito: false }]);
    expect(b[2].trechos).toEqual([{ texto: "* NEE = Necessidade Educacional Especial", negrito: false }]);
  });

  it("os escapes: \\| não separa célula, \\* não abre negrito; linha curta ganha células vazias", () => {
    const [t] = markdownSimples("| a | b |\n|---|---|\n| x \\| y | \\*\\*z\\*\\* |\n| só |");
    expect(t.linhas[0].map((c) => c.map((x) => x.texto).join(""))).toEqual(["x | y", "**z**"]);
    expect(t.linhas[0][1][0].negrito).toBe(false);
    expect(t.linhas[1].map((c) => c.map((x) => x.texto).join(""))).toEqual(["só", ""]);
    expect(trechos("um \\# e \\_ e \\\\")).toEqual([{ texto: "um # e _ e \\", negrito: false }]);
  });

  it("uma linha com | sem a separadora continua parágrafo", () => {
    expect(markdownSimples("a | b\nc").map((x) => x.tipo)).toEqual(["p"]);
  });
});
