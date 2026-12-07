import { describe, it, expect } from "vitest";
import { textoPendencia, donosPendencia } from "./pendenciaFnde.js";
import { textoRetido, textoValorEscola } from "./pendenciaFnde.js";

describe("pendenciaFnde (#762)", () => {
  it("diz de quem é e de que exercício", () => {
    expect(textoPendencia({ pendencia_atual: true, pendencia_uex: true, pendencia_eex: false, pendencia_exercicio: 2024 }))
      .toBe("há pendência da escola (UEx), exercício 2024");
    expect(textoPendencia({ pendencia_atual: true, pendencia_uex: true, pendencia_eex: true, pendencia_exercicio: 2025 }))
      .toBe("há pendência da escola (UEx) e da rede (EEx/EM), exercício 2025");
    expect(donosPendencia({ pendencia_eex: true })).toEqual(["da rede (EEx/EM)"]);
  });
  it("sem pendência é —, e sem o dono não inventa", () => {
    expect(textoPendencia({ pendencia_atual: false })).toBe("—");
    expect(textoPendencia({ pendencia_atual: true })).toBe("há pendência");
  });
});

describe("#788: o PDDE devido e o pago", () => {
  const l = (dono, escolas, devido, pago) => ({ dono, escolas, devido, pago, sem_pagar: Math.max(devido - pago, 0) });
  it("a frase da prefeitura: nada pago ou o parcial", () => {
    expect(textoRetido({ exercicios: [2025], linhas: [l("eex", 47, 247072, 0)] })).toMatch(/^47 escola\(s\) com pendência da prefeitura: R\$\s*247\.072,00 devidos em 2025, nada pago\.$/);
    expect(textoRetido({ exercicios: [2025], linhas: [l("eex", 2, 1000, 400)] })).toMatch(/R\$\s*400,00 pagos \(R\$\s*600,00 sem pagar\)/);
  });
  it("sem escola da prefeitura: nada", () => {
    expect(textoRetido({ exercicios: [2025], linhas: [l("eex", 0, 0, 0)] })).toBeNull();
    expect(textoRetido(null)).toBeNull();
  });
  it("o valor da escola; sem registro, vazio (nunca 0)", () => {
    expect(textoValorEscola({ devido: 3500, pago: 0 })).toMatch(/devido R\$\s*3\.500,00, pago R\$\s*0,00/);
    expect(textoValorEscola({ devido: null })).toBe("");
  });
});
