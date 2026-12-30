// #1116 (BP-01): a equipe das escolas na conta da rede, com a busca pelo nome.
import { describe, it, expect } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import RedeEquipe from "./RedeEquipe.svelte";

const esc = (cod, nome, pct) => ({ cod_inep: cod, nome, pessoas: 2, pct_temporarios: pct, multi_escola: 1,
  funcoes: [{ funcao: "magisterio", n: 1 }, { funcao: "auxiliar", n: 0 }, { funcao: "apoio", n: 1 }],
  vinculos: [{ vinculo: "efetivo", n: 1 }, { vinculo: "temporario", n: 1 }, { vinculo: "outro", n: 0 }] });
const rede = (busca = null) => ({ co_municipio: 6011601, municipio: "Vila Demo", ano: 2025, anos: [2025], mes: 12, mes_nome: "Dezembro",
  pessoas_multi_escola: 1, so_secretaria: 2, pct_temporarios: 40,
  efetivos: { pct_magisterio: 56.3, pct_nao_docentes: 60, meta_pct_magisterio: 90, meta_pct_nao_docentes: 50, vinculo_incerto: false }, escolas: [esc(1, "Escola B", 50), esc(2, "Escola A", 0)], busca });
const BASE = { metodo: "equipe-v1", como: "A pessoa conta uma vez por escola.", aviso: "A folha é a declarada.", estadual_sem_folha: false, busca_min: 3 };

describe("RedeEquipe (#1116)", () => {
  it("a frase, a busca pelo nome e as escolas", async () => {
    let pedido = null;
    server.use(http.get("/api/rede/equipe", ({ request }) => {
      pedido = new URL(request.url).searchParams.get("nome");
      return HttpResponse.json({ ...BASE, redes: [rede(pedido ? { termo: pedido, total: 1, pessoas: [
        { nome: "BIA DEMO", escolas: [{ cod_inep: 1, nome: "Escola A" }, { cod_inep: 2, nome: "Escola B" }], secretaria: false, funcoes: ["magistério"], vinculos: ["temporário"] }] } : null)] });
    }));
    render(RedeEquipe);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("Em dezembro de 2025, a folha de Vila Demo põe a equipe em 2 escolas; 1 pessoa está em duas escolas ou mais e 2 estão só no total da Secretaria");
    expect(screen.queryAllByTestId("rede-equipe-escola")).toHaveLength(0);
    await fireEvent.click(screen.getByRole("button", { name: /A equipe de cada escola/ }));
    expect(screen.getAllByTestId("rede-equipe-escola")).toHaveLength(2);
    expect(screen.getAllByTestId("resposta-item")[0]).toHaveTextContent("56,3% do magistério é efetivo na folha (a referência do PNE é 90%)");
    const campo = screen.getByTestId("rede-equipe-termo");
    await fireEvent.input(campo, { target: { value: "bi" } });
    expect(screen.getByRole("button", { name: "Buscar" })).toBeDisabled();
    await fireEvent.input(campo, { target: { value: "bia" } });
    await fireEvent.submit(screen.getByTestId("rede-equipe-busca"));
    const p = await screen.findByTestId("rede-equipe-pessoa");
    expect(pedido).toBe("bia");
    expect(p).toHaveTextContent("Escola A e Escola B");
    expect(screen.getByTestId("rede-equipe-resultado")).toHaveTextContent('1 pessoa com "bia" no nome.');
    expect(screen.getByTestId("rede-equipe-como")).toHaveTextContent("O CPF não é mostrado");
  });

  it("sem rede municipal", async () => {
    server.use(http.get("/api/rede/equipe", () => HttpResponse.json({ ...BASE, redes: [], estadual_sem_folha: true })));
    render(RedeEquipe);
    expect(await screen.findByTestId("rede-equipe-sem-municipal")).toBeInTheDocument();
    expect(screen.getByTestId("rede-equipe-estadual")).toBeInTheDocument();
  });
});
