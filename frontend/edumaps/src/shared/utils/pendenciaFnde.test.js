import { describe, it, expect } from "vitest";
import { textoPendencia, donosPendencia } from "./pendenciaFnde.js";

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
