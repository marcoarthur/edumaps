import { describe, it, expect } from "vitest";
import { quando, respostaEscolaEquipe, respostaRedeEquipe, ondeEquipe, buscaValida, nDe } from "./equipe.js";

const comp = {
  pessoas: 3, pct_temporarios: 33.3, multi_escola: 1,
  funcoes: [{ funcao: "magisterio", n: 2 }, { funcao: "auxiliar", n: 1 }, { funcao: "apoio", n: 0 }],
  vinculos: [{ vinculo: "efetivo", n: 2 }, { vinculo: "temporario", n: 1 }, { vinculo: "outro", n: 0 }],
};

describe("equipe", () => {
  it("quando", () => expect(quando({ mes_nome: "Novembro", ano: 1997 })).toBe("novembro de 1997"));
  it("nDe lê função e vínculo", () => {
    expect(nDe(comp, "magisterio")).toBe(2);
    expect(nDe(comp, "temporario")).toBe(1);
  });
  it("a resposta da escola", () => {
    const r = respostaEscolaEquipe({ ano: 1997, mes_nome: "Novembro", escola: comp, rede: { pct_temporarios: 40 },
      tambem_em_outra: [{ nome: "BIA" }] });
    expect(r.frase).toBe("Em novembro de 1997, a folha põe 3 pessoas na escola: 2 no magistério, 1 como auxiliar e 0 no apoio e na administração.");
    expect(r.itens.map((i) => i.texto)).toEqual(["33,3% da equipe é temporária; na rede, 40%.", "1 pessoa da equipe está também em outra escola da rede."]);
  });
  it("a escola fora da folha", () => {
    expect(respostaEscolaEquipe({ escola: null }).frase).toMatch(/não traz esta escola/);
  });
  it("a resposta da rede", () => {
    const r = respostaRedeEquipe({ municipio: "Vila", ano: 1997, mes_nome: "Novembro", pessoas_multi_escola: 1, so_secretaria: 1,
      pct_temporarios: 40, escolas: [{ nome: "B", pct_temporarios: 50 }, { nome: "A", pct_temporarios: 33.3 }] });
    expect(r.frase).toBe("Em novembro de 1997, a folha de Vila põe a equipe em 2 escolas; 1 pessoa está em duas escolas ou mais e 1 está só no total da Secretaria, sem escola.");
    expect(r.itens[1].texto).toBe("A escola com a maior parte de temporários: B (50%).");
  });
  it("a rede sem folha", () => expect(respostaRedeEquipe({ municipio: "Vila" }).frase).toMatch(/não está na base do EduMaps/));
  it("onde", () => {
    expect(ondeEquipe({ escolas: [{ nome: "A" }, { nome: "B" }], secretaria: true })).toBe("A, B e o total da Secretaria");
    expect(ondeEquipe({ escolas: [], secretaria: true })).toBe("só o total da Secretaria");
    expect(ondeEquipe({ escolas: [{ nome: "A" }] })).toBe("A");
  });
  it("busca com 3 letras ou mais", () => {
    expect(buscaValida(" bi ")).toBe(false);
    expect(buscaValida("bia")).toBe(true);
  });
});

import { resumoEquipePublica } from "./equipe.js";
describe("resumoEquipePublica (#1122)", () => {
  it("só contagens", () => {
    const r = resumoEquipePublica({ ano: 1997, mes_nome: "Novembro", escola: comp, rede: { pct_temporarios: 40 } });
    expect(r.frase).toMatch(/^Em novembro de 1997, a folha põe 3 pessoas na escola/);
    expect(r.linhas).toEqual(["33,3% da equipe é temporária; na rede, 40%.", "1 pessoa está também em outra escola da rede."]);
  });
  it("sem escola na folha", () => expect(resumoEquipePublica({ escola: null })).toBe(null));
});
