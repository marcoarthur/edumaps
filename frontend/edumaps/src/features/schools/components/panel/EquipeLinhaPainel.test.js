// #1137 (rodada PE, PE-01): a linha da equipe no painel público da escola.
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../../mocks/server.js";
import EquipeLinhaPainel from "./EquipeLinhaPainel.svelte";
import { linhaEquipePainel } from "@/features/rede/utils/equipe.js";

const COM = { tem_folha: true, ano: 2025, mes: 12, mes_nome: "Dezembro",
  escola: { pessoas: 93, pct_temporarios: 52.7 }, rede: { pct_temporarios: 39.5 } };

describe("linhaEquipePainel (#1137)", () => {
  it("as pessoas, a parte temporária ao lado da rede e o link da folha do mês", () => {
    const l = linhaEquipePainel(COM, "51171805");
    expect(l.texto).toBe("Em dezembro de 2025, a folha põe 93 pessoas na escola; 52,7% da equipe é temporária (na rede, 39,5%).");
    expect(l.href).toBe("/escola/payroll?inep=51171805&date=12-2025");
  });
  it("sem folha da rede, ou sem a escola na folha, diz isso e não põe link", () => {
    expect(linhaEquipePainel({ tem_folha: false }, "1")).toEqual({ texto: expect.stringMatching(/não está na base do EduMaps/), href: null });
    expect(linhaEquipePainel({ tem_folha: true, escola: null }, "1").texto).toMatch(/não traz esta escola/);
    expect(linhaEquipePainel(null, "1")).toBeNull();
  });
});

describe("EquipeLinhaPainel (#1137)", () => {
  it("mostra a linha com o link, sem nomes", async () => {
    server.use(http.get("/api/school/:codInep/equipe", () => HttpResponse.json(COM)));
    render(EquipeLinhaPainel, { inep: "51171805" });
    const p = await screen.findByTestId("painel-equipe");
    expect(p).toHaveTextContent("93 pessoas");
    expect(screen.getByTestId("painel-equipe-link")).toHaveAttribute("href", "/escola/payroll?inep=51171805&date=12-2025");
  });
  it("com erro da API, não aparece", async () => {
    server.use(http.get("/api/school/:codInep/equipe", () => HttpResponse.json({}, { status: 500 })));
    render(EquipeLinhaPainel, { inep: "1" });
    await new Promise((r) => setTimeout(r, 50));
    expect(screen.queryByTestId("painel-equipe")).toBeNull();
  });
});
