import { describe, it, expect } from "vitest";
import { respostaEscola, idebRecente, resumoEtapas, resumoInfra } from "./respostaEscola.js";

describe("respostaEscola (#1012)", () => {
  it("o IDEB do ano mais recente, por etapa", () => {
    expect(idebRecente([
      { ano: 2021, etapa: "fundamental_i", ideb_observado: 5.1 },
      { ano: 2023, etapa: "fundamental_i", ideb_observado: 5.8 },
      { ano: 2023, etapa: "fundamental_ii", ideb_observado: 4.6 },
      { ano: 2023, etapa: "ensino_medio", ideb_observado: null },
    ]).texto).toBe("IDEB 5,8 nos anos iniciais e 4,6 nos anos finais em 2023");
    expect(idebRecente([])).toBeNull();
  });

  it("a posição do IDEB no município e o básico que falta", () => {
    const r = respostaEscola(
      { id_escola: "60001", anoCenso: 2025, infraestrutura: { agua_potavel: false, energia: true, esgoto: false, alimentacao: null } },
      [{ ano: 2023, etapa: "fundamental_i", ideb_observado: 4.7 }],
      [
        { indicador: { id: "ideb_anos_iniciais", label: "IDEB – Anos Iniciais", valor: 4.7 }, ano: 2023, ranking: { municipio: { posicao: 76, total: 81 } } },
        { indicador: { id: "taxa_aprovacao_fund_i", label: "Aprovação", valor: 100 }, ano: 2023, ranking: { municipio: { posicao: 1, total: 81 } } },
      ],
    );
    expect(r.frase).toBe("IDEB 4,7 nos anos iniciais em 2023.");
    expect(r.itens.map((i) => i.texto)).toEqual([
      "IDEB, Anos Iniciais: 76ª de 81 escolas no município (2023)",
      "O Censo 2025 registra a escola sem água potável e esgoto",
    ]);
    expect(r.itens[0].acao.href).toBe("/escola/ranking?inep=60001");
    expect(r.itens[1].nivel).toBe("acao");
  });

  it("sem IDEB, diz isso; sem dado não é falta", () => {
    const r = respostaEscola({ id_escola: "1", infraestrutura: { agua_potavel: null } }, [], []);
    expect(r.frase).toBe("A escola não tem IDEB publicado.");
    expect(r.itens).toEqual([]);
  });

  it("etapas e infraestrutura numa linha cada", () => {
    expect(resumoEtapas({ creche: true, pre_escola: true, fundamental_i: true, eja: null })).toBe(
      "Oferece creche, pré-escola e anos iniciais.");
    expect(resumoEtapas({})).toBe("O Censo não registra etapa oferecida.");
    expect(resumoInfra({ agua_potavel: true, energia: true, internet: false, biblioteca: false, quadra_esportes: false, acessibilidade: false, alimentacao: null }))
      .toBe("Tem 2 de 6 itens; falta internet, biblioteca / sala de leitura, quadra de esportes e mais 1.");
    expect(resumoInfra({ agua_potavel: true, energia: true, internet: null })).toBe("Tem todos os 2 itens com dado no Censo.");
  });
});
