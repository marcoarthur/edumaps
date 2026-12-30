import { describe, it, expect, beforeEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { setApiToken } from "@/shared/api/client.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeDocumentoEquipe from "./RedeDocumentoEquipe.svelte";
import { textosDocumentoEquipe } from "../utils/equipe.js";

// #1141 (rodada DC, DC-01): a equipe na folha no documento para o conselho.
const REDE = {
  co_municipio: 6097400, municipio: "Vila Esperança", anos: [2025], ano: 2025, mes: 12, mes_nome: "Dezembro",
  escolas: [{ cod_inep: 1 }, { cod_inep: 2 }], pessoas_multi_escola: 3, so_secretaria: 5, pct_temporarios: 39.5,
  efetivos: { vinculo_incerto: false, pct_magisterio: 61.2, pct_nao_docentes: 44, meta_pct_magisterio: 90, meta_pct_nao_docentes: 50 },
};

describe("textosDocumentoEquipe (#1141)", () => {
  it("a frase da rede, os temporários e os efetivos com a referência do PNE", () => {
    const t = textosDocumentoEquipe(REDE, 2025);
    expect(t.titulo).toBe("A equipe na folha (dezembro de 2025)");
    expect(t.aviso).toBeNull();
    expect(t.linhas.join(" ")).toMatch(/2 escolas/);
    expect(t.linhas.join(" ")).toMatch(/39,5% dos vínculos nas escolas são temporários/);
    expect(t.linhas.join(" ")).toMatch(/61,2% do magistério é efetivo na folha \(a referência do PNE é 90%\)/);
  });
  it("o ano do conselho sem folha: vale o mais recente, e diz", () => {
    expect(textosDocumentoEquipe(REDE, 2026).aviso).toBe("A folha de 2026 não está na base do EduMaps; vale a mais recente, de 2025.");
  });
  it("sem folha: o aviso, sem linhas", () => {
    const t = textosDocumentoEquipe({ municipio: "X", anos: [] }, 2026);
    expect(t.linhas).toEqual([]);
    expect(t.aviso).toMatch(/não está na base do EduMaps/);
  });
});

describe("RedeDocumentoEquipe (#1141)", () => {
  beforeEach(() => setApiToken(REDE_TOKEN));

  it("mostra a seção com as contagens, sem nomes", async () => {
    server.use(http.get("/api/rede/equipe", () => HttpResponse.json({ redes: [REDE] })));
    render(RedeDocumentoEquipe, { ano: 2025 });
    const s = await screen.findByTestId("doc-equipe");
    expect(await screen.findByRole("heading", { name: "A equipe na folha (dezembro de 2025)" })).toBeInTheDocument();
    expect(s).toHaveTextContent("sem nomes");
  });
  it("o erro não derruba o documento", async () => {
    server.use(http.get("/api/rede/equipe", () => HttpResponse.json({ error: "x" }, { status: 500 })));
    render(RedeDocumentoEquipe, { ano: 2025 });
    expect(await screen.findByText("Não foi possível ler a folha da rede.")).toBeInTheDocument();
  });
  it("conta sem rede municipal: não aparece", async () => {
    server.use(http.get("/api/rede/equipe", () => HttpResponse.json({ redes: [] })));
    render(RedeDocumentoEquipe, { ano: 2025 });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("doc-equipe")).toBeNull();
  });
});
