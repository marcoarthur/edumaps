import { describe, it, expect } from "vitest";
import { lacunas } from "./lacunaPrograma.js";

describe("lacunas (#749, #772): a lista do servidor", () => {
  const e = lacunas([{ ano: 2024, programa: "PNAE" }]);
  it("o ano da lista é lacuna", () => expect(e(2024, "PNAE")).toBe(true));
  it("outro ano ou programa não é", () => {
    expect(e(2023, "PNAE")).toBe(false);
    expect(e(2024, "PNATE")).toBe(false);
  });
  it("sem lista, nada é lacuna", () => expect(lacunas(undefined)(2024, "PNAE")).toBe(false));
});
