import { describe, it, expect } from "vitest";
import { linkAbsoluto } from "./qrLink.js";

describe("linkAbsoluto (#1175)", () => {
  it("completa o caminho com o endereço do site e mantém o link completo", () => {
    expect(linkAbsoluto("/inscricao/abc", "https://edumaps.exemplo")).toBe("https://edumaps.exemplo/inscricao/abc");
    expect(linkAbsoluto("https://outro.exemplo/inscricao/abc", "https://edumaps.exemplo")).toBe("https://outro.exemplo/inscricao/abc");
    expect(linkAbsoluto(null)).toBe("");
  });
});
