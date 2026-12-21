import { describe, it, expect, vi } from "vitest";
import { respostaPainel } from "./respostaPainel.js";

describe("respostaPainel (#1010)", () => {
  it("sem pendências: nada pede ação", () => {
    const r = respostaPainel({ apontes: 0, naoConfirmada: null }, { imagens_pendentes: { fora_do_ar: 0, na_fila: 0 } });
    expect(r.frase).toBe("Nada pede ação agora.");
    expect(r.itens).toEqual([]);
  });

  it("junta o assessor e o Mural, no singular e no plural", () => {
    const ver = vi.fn();
    const r = respostaPainel(
      { apontes: 2, naoConfirmada: null },
      { imagens_pendentes: { fora_do_ar: 1, na_fila: 2 }, contestacoes_pendentes: 1 },
      { verApontes: ver },
    );
    expect(r.frase).toBe("A escola tem 4 coisas para resolver:");
    expect(r.itens.map((i) => i.texto)).toEqual([
      "o assessor tem 2 apontes sobre os dados da escola",
      "1 foto do Mural está fora do ar por pedido de retirada ou pela secretaria",
      "2 fotos já revisadas receberam um pedido novo de retirada",
      "1 contestação de parceria espera a resposta da escola",
    ]);
    expect(r.itens[0].acao.onclick).toBe(ver);
    expect(r.itens[1].acao.href).toBe("/gestor/mural");
  });

  it("a conta não confirmada é uma pendência, e o Mural suspenso é só informação", () => {
    const r = respostaPainel({ apontes: 0, naoConfirmada: "A secretaria ainda não confirmou." }, { fora_do_ar: { texto: "Período eleitoral." } });
    expect(r.frase).toBe("A escola tem 1 coisa para resolver:");
    expect(r.itens[0].texto).toMatch(/^a secretaria ainda não confirmou esta conta/);
    expect(r.itens[1]).toMatchObject({ nivel: "info", texto: "o Mural da escola está fora do ar: Período eleitoral." });
  });

  it("sem leitura (null) não quebra", () => {
    expect(respostaPainel(null, null).frase).toBe("Nada pede ação agora.");
  });

  it("#1031: os pedidos da rede em aberto, com os atrasados; a conta não confirmada não conta", () => {
    const pedidos = { confirmada: 1, pedidos: [{ situacao: "atrasado" }, { situacao: "pendente" }, { situacao: "respondido" }] };
    const r = respostaPainel({ apontes: 0 }, {}, {}, pedidos);
    expect(r.frase).toBe("A escola tem 1 coisa para resolver:");
    expect(r.itens[0]).toMatchObject({ texto: "a rede tem 2 pedidos para a escola responder (1 atrasado)", acao: { href: "/gestor/pedidos" } });
    expect(respostaPainel({ apontes: 0 }, {}, {}, { confirmada: 0, abertos: 2, pedidos: [] }).itens).toEqual([]);
  });
});
