// os botões "Baixar CSV" entregam o arquivo ao navegador (#717, #719, #720, #722)
import { describe, it, expect, vi } from "vitest";
import { salvarDownload } from "./salvarDownload.js";

describe("salvarDownload", () => {
  it("cria o link com o nome do arquivo e clica", () => {
    URL.createObjectURL = vi.fn(() => "blob:x");
    URL.revokeObjectURL = vi.fn();
    const clique = vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(function () {
      expect(this.download).toBe("dados.csv");
      expect(this.getAttribute("href")).toBe("blob:x");
    });
    expect(salvarDownload({ blob: new Blob(["a;b"]), filename: "dados.csv" })).toBe("dados.csv");
    expect(clique).toHaveBeenCalledTimes(1);
    expect(URL.createObjectURL).toHaveBeenCalled();
    clique.mockRestore();
  });
});
