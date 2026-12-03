import { describe, it, expect } from "vitest";
import { lacunas } from "./lacunaPrograma.js";

describe("lacunas (#749)", () => {
  const l = [
    { ano: 2023, programa: "PNAE" }, { ano: 2025, programa: "PNAE" },
    { ano: 2024, programa: "ACAO_00VI" },
    { ano: 2023, programa: "PROINFANCIA" }, { ano: 2024, programa: "PROINFANCIA" },
  ];
  const e = lacunas(l);
  it("o ano entre dois anos com o programa é lacuna", () => expect(e(2024, "PNAE")).toBe(true));
  it("ano com o programa não é lacuna", () => expect(e(2023, "PNAE")).toBe(false));
  it("fora do intervalo do programa não é lacuna", () => {
    expect(e(2023, "ACAO_00VI")).toBe(false);
    expect(e(2025, "PROINFANCIA")).toBe(false);
  });
});
