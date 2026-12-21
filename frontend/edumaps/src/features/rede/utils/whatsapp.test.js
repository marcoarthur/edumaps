import { describe, it, expect } from "vitest";
import { mesExtenso, reais, gastoTexto, respostaWhatsapp } from "./whatsapp.js";

const conta = (x = {}) => ({ configurada: true, ligado: true, verificado_em: "2026-12-21T10:00:00Z", suspenso: false,
  modelos: [{ tipo: "reuniao", usavel: true }], gasto: { meses: [] }, ...x });

describe("whatsapp da rede (textos)", () => {
  it("formata mês e reais", () => {
    expect(mesExtenso("2026-12")).toBe("dezembro de 2026");
    expect(reais(0.15)).toBe("R$ 0,15");
  });
  it("sem preço, só a contagem; nunca R$ 0", () => {
    expect(gastoTexto({ cobradas: 3, estimativa: null })).toBe("3 mensagens cobradas");
    expect(gastoTexto({ cobradas: 1, estimativa: 0.05 })).toBe("R$ 0,05 estimados em 1 mensagem cobrada");
  });
  it("a frase-resposta: ligado, com o gasto do mês", () => {
    const c = conta({ gasto: { meses: [{ mes: "2026-12", cobradas: 3, estimativa: 0.15, escolas: [{}, {}] }] } });
    expect(respostaWhatsapp(c, "2026-12").frase).toBe("O WhatsApp da rede está ligado; em dezembro, R$ 0,15 estimados em 3 mensagens cobradas de 2 escolas.");
    expect(respostaWhatsapp(conta(), "2026-12").frase).toContain("nenhuma mensagem cobrada");
  });
  it("desligado: o que falta", () => {
    const r = respostaWhatsapp(conta({ ligado: false, verificado_em: null }), "2026-12");
    expect(r.frase).toContain("desligado");
    expect(r.itens.map((i) => i.texto)).toEqual(["Teste a conexão com a Meta."]);
    expect(respostaWhatsapp({ configurada: false, modelos: [] }, "2026-12").frase).toBe("O WhatsApp da rede não está cadastrado.");
    expect(respostaWhatsapp(conta({ ligado: false, suspenso: true, suspenso_motivo: "Spam." }), "2026-12").itens[0].texto)
      .toBe("A administração suspendeu o WhatsApp da rede: Spam.");
  });
});
