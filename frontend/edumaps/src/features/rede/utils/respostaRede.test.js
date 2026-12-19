import { describe, it, expect, vi } from "vitest";
import { respostaRede } from "./respostaRede.js";

const PAINEL = {
  totais: { escolas: 3, sem_plano_vigente: 1, acoes_atrasadas: 3 },
  escolas: [{ plano: { n_atrasadas: 2 } }, { plano: { n_atrasadas: 1 } }, { plano: null }],
};

describe("respostaRede (#1011)", () => {
  it("junta planos, contas e o Mural, no singular e no plural", () => {
    const filtrar = vi.fn();
    const r = respostaRede(PAINEL, { totais: { a_confirmar: 1 } }, { fila: [{}, {}] }, { filtrar });
    expect(r.frase).toBe("A rede tem 4 coisas para acompanhar:");
    expect(r.itens.map((i) => i.texto)).toEqual([
      "1 escola está sem plano de gestão vigente",
      "2 escolas têm ações atrasadas no plano (3 ações)",
      "1 conta de escola espera a confirmação da secretaria",
      "2 fotos do Mural estão fora do ar ou com pedido de retirada",
    ]);
    r.itens[0].acao.onclick();
    r.itens[1].acao.onclick();
    expect(filtrar.mock.calls).toEqual([["sem_plano"], ["atrasadas"]]);
    expect(r.itens[2].acao.href).toBe("/rede/escolas");
    expect(r.itens[3].acao.href).toBe("/rede/mural");
  });

  it("sem pendência: nada pede ação", () => {
    const r = respostaRede({ totais: { sem_plano_vigente: 0 }, escolas: [] }, { totais: { a_confirmar: 0 } }, { fila: [] });
    expect(r.frase).toBe("Nada pede ação na rede agora.");
    expect(r.itens).toEqual([]);
  });

  it("leituras que falharam (null) não quebram", () => {
    expect(respostaRede(null, null, null).frase).toBe("Nada pede ação na rede agora.");
  });
});
