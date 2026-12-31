// #1116 (BP-01): a equipe da escola, na conta da escola.
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import EquipePage from "./EquipePage.svelte";

const COMP = {
  pessoas: 3, pct_temporarios: 33.3, multi_escola: 1,
  funcoes: [{ funcao: "magisterio", rotulo: "magistério", n: 2 }, { funcao: "auxiliar", rotulo: "auxiliar educacional", n: 1 }, { funcao: "apoio", rotulo: "apoio e administração", n: 0 }],
  vinculos: [{ vinculo: "efetivo", rotulo: "efetivo", n: 2 }, { vinculo: "temporario", rotulo: "temporário", n: 1 }, { vinculo: "outro", rotulo: "outro vínculo", n: 0 }],
};
const DADOS = { tem_folha: true, ano: 2025, anos: [2025, 2024], mes: 12, mes_nome: "Dezembro", escola: COMP,
  rede: { escolas: 2, pessoas: 5, pct_temporarios: 40 }, metodo: "equipe-v1", como: "A pessoa conta uma vez por escola.", aviso: "A folha é a que o município declarou.",
  tambem_em_outra: [{ nome: "BIA DEMO", outras: [{ cod_inep: 2, nome: "Escola B" }], funcoes: ["magistério"], vinculos: ["temporário"] }] };

describe("EquipePage (#1116)", () => {
  it("a frase, a composição, quem está em outra escola e o método", async () => {
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 60116001, access_role: "gestor" })),
      http.get("/api/gestor/60116001/equipe", () => HttpResponse.json(DADOS)),
    );
    render(EquipePage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Em dezembro de 2025, a folha põe 3 pessoas na escola: 2 no magistério, 1 como auxiliar");
    expect(screen.getByTestId("equipe-composicao")).toHaveTextContent("temporário");
    expect(screen.getByTestId("equipe-ano")).toBeInTheDocument();
    expect(screen.getByTestId("equipe-outra-pessoa")).toHaveTextContent("BIA DEMO (magistério): também em Escola B");
    expect(screen.getByTestId("equipe-como")).toHaveTextContent("O CPF não é mostrado");
  });

  it("a escola fora da folha", async () => {
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 60116001, access_role: "gestor" })),
      http.get("/api/gestor/60116001/equipe", () => HttpResponse.json({ tem_folha: false, metodo: "equipe-v1", como: "", aviso: "" })),
    );
    render(EquipePage);
    expect(await screen.findByTestId("equipe-sem-folha")).toBeInTheDocument();
  });
});
