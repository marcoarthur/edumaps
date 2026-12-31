// #1151 (rodada RB, RB-01): as listas da conta da rede em CSV.
import { describe, it, expect } from "vitest";
import { csvAcumuloRede, csvEquipeEscolas } from "./listasCsv.js";

describe("csvAcumuloRede (#1151)", () => {
  const rede = { municipio: "Vila Esperança (ZZ)", mes: 12, pessoas: [
    { nome: "PESSOA UM", carga_rede: 50, carga_total: 90, escolas_rede: 1, outros: ["Lagoa Serena (ZZ)"], acima_60: true, outro_municipio: true, cpf: "xxx" },
  ] };
  it("as colunas da tela, o mês, o método e o aviso; sem CPF", () => {
    const t = csvAcumuloRede(rede, { ano: 2025, limite: 60, metodo: "acumulo-v1", aviso: "É indício, não irregularidade." });
    expect(t.nome).toBe("acumulo-vila-esperanca-zz-2025-12.csv");
    expect(t.linhas).toEqual([["PESSOA UM", 50, 90, "1 escola da rede; também em Lagoa Serena (ZZ)", "acima de 60 h e em outro município",
      "dezembro", 2025, "acumulo-v1: É indício, não irregularidade."]]);
    expect(t.cabecalho.join(" ")).not.toMatch(/CPF/i);
    expect(JSON.stringify(t.linhas)).not.toContain("xxx");
  });
});

describe("csvEquipeEscolas (#1151)", () => {
  it("só contagens por escola, sem nomes de pessoas", () => {
    const rede = { municipio: "Vila", ano: 2025, mes: 12, mes_nome: "Dezembro", escolas: [
      { nome: "EM Ipê", cod_inep: 60974001, pessoas: 14, funcoes: [{ funcao: "magisterio", n: 12 }, { funcao: "auxiliar", n: 1 }, { funcao: "apoio", n: 1 }], pct_temporarios: 28.6, multi_escola: 1 },
    ] };
    const t = csvEquipeEscolas(rede, "equipe-v1");
    expect(t.nome).toBe("equipe-escolas-vila-2025-12.csv");
    expect(t.linhas[0].slice(0, 6)).toEqual(["EM Ipê", 60974001, 14, 12, 1, 1]);
    expect(t.linhas[0].slice(6)).toEqual([28.6, 1, "dezembro", 2025, "equipe-v1"]);
  });
});
