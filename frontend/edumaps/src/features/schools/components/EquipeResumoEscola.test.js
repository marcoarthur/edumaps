// #1122 (EQ-02): a equipe da escola em público, só contagens.
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import EquipeResumoEscola from "./EquipeResumoEscola.svelte";

const COMP = { pessoas: 3, pct_temporarios: 33.3, multi_escola: 1,
  funcoes: [{ funcao: "magisterio", n: 2 }, { funcao: "auxiliar", n: 1 }, { funcao: "apoio", n: 0 }],
  vinculos: [{ vinculo: "efetivo", n: 2 }, { vinculo: "temporario", n: 1 }, { vinculo: "outro", n: 0 }] };

describe("EquipeResumoEscola (#1122)", () => {
  it("a composição, os temporários ao lado da rede e quantos em outra escola", async () => {
    server.use(http.get("/api/school/60116001/equipe", () => HttpResponse.json({ tem_folha: true, ano: 2025, mes: 12, mes_nome: "Dezembro",
      escola: COMP, rede: { pct_temporarios: 40, escolas: 2 }, metodo: "equipe-v1", como: "A pessoa conta uma vez por escola." })));
    render(EquipeResumoEscola, { inep: "60116001" });
    expect(await screen.findByTestId("equipe-publica-frase")).toHaveTextContent("Em dezembro de 2025, a folha põe 3 pessoas na escola");
    expect(screen.getByTestId("equipe-publica")).toHaveTextContent("1 pessoa está também em outra escola da rede.");
    expect(screen.getByTestId("equipe-publica-vinculos")).toHaveTextContent("2 efetivos, 1 temporários");
  });
  it("sem folha, não aparece", async () => {
    server.use(http.get("/api/school/1/equipe", () => HttpResponse.json({ tem_folha: false })));
    render(EquipeResumoEscola, { inep: "1" });
    await new Promise((r) => setTimeout(r, 30));
    expect(screen.queryByTestId("equipe-publica")).toBeNull();
  });
});
