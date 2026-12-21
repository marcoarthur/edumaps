// #1031: os pedidos da rede (funções puras).
import { describe, it, expect } from "vitest";
import { quandoVence, respostaEscola, respostaRede, dataCurta, dataBr } from "./pedidos.js";

describe("pedidos", () => {
  it("datas e o vencimento", () => {
    expect(dataCurta("2094-03-05")).toBe("05/03");
    expect(dataBr("2094-03-05")).toBe("05/03/2094");
    expect(quandoVence({ situacao: "atrasado", prazo: "2094-03-05" })).toBe("venceu em 05/03");
    expect(quandoVence({ situacao: "pendente", prazo: "2094-03-10", dias: 0 })).toBe("vence hoje");
    expect(quandoVence({ situacao: "pendente", prazo: "2094-03-11", dias: 1 })).toBe("vence amanhã");
    expect(quandoVence({ situacao: "pendente", prazo: "2094-03-20", dias: 10 })).toBe("vence em 20/03 (10 dias)");
  });

  it("a frase da escola", () => {
    const p = (id, situacao, extra = {}) => ({ id, titulo: `Pedido ${id}`, situacao, prazo: "2094-03-20", dias: 10, ...extra });
    const r = respostaEscola({ confirmada: 1, pedidos: [p(1, "atrasado", { prazo: "2094-03-05" }), p(2, "pendente"), p(3, "respondido")] });
    expect(r.frase).toBe("A rede pediu 2 coisas à escola:");
    expect(r.itens[0]).toMatchObject({ texto: "Pedido 1: venceu em 05/03", acao: { href: "#pedido-1" } });
    expect(respostaEscola({ confirmada: 1, pedidos: [p(3, "respondido")] }).frase).toBe("Nada a responder à rede agora.");
    const nc = respostaEscola({ confirmada: 0, abertos: 2, pedidos: [] });
    expect(nc.frase).toBe("A rede tem 2 pedidos abertos para a escola.");
    expect(nc.itens[0].texto).toMatch(/confirmar esta conta/);
    expect(respostaEscola({ confirmada: 0, abertos: 0, pedidos: [] }).frase).toBe("A rede não pediu nada à escola.");
  });

  it("a frase da rede", () => {
    const base = { pedidos: [{}] };
    expect(respostaRede({ ...base, resumo: { abertos: 2, escolas_sem_resposta: 12, atrasadas: 3 } }).frase)
      .toBe("2 pedidos abertos; 12 escolas ainda não responderam.");
    expect(respostaRede({ ...base, resumo: { abertos: 2, escolas_sem_resposta: 12, atrasadas: 3 } }).itens[0].texto)
      .toBe("3 escolas estão atrasadas em ao menos um pedido");
    expect(respostaRede({ ...base, resumo: { abertos: 0, escolas_sem_resposta: 0, atrasadas: 0 } }).frase).toBe("Todas as escolas responderam os pedidos da rede.");
    expect(respostaRede({ pedidos: [], resumo: {} }).frase).toBe("A rede ainda não fez pedidos às escolas.");
  });
});
