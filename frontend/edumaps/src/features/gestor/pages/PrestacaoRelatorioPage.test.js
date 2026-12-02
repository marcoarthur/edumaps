import { describe, it, expect, beforeEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import PrestacaoRelatorioPage from "./PrestacaoRelatorioPage.svelte";

const INEP = 60717001;

describe("PrestacaoRelatorioPage", () => {
  beforeEach(() => {
    localStorage.clear();
    localStorage.setItem("edumaps_gestor_token", "tok");
    window.history.pushState({}, "", "/gestor/dinheiro/prestacao?ano=2024");
  });

  it("o demonstrativo e a relação de pagamentos, com o que falta 'a preencher'", async () => {
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: INEP })),
      http.get(`/api/gestor/${INEP}/pdde/prestacao/relatorio`, ({ request }) => {
        expect(new URL(request.url).searchParams.get("ano")).toBe("2024");
        return HttpResponse.json({
          codigo_inep: INEP, escola: "A Escola", ano: 2024, aviso: "O EduMaps não envia nada ao FNDE.",
          demonstrativo: { saldo_anterior: null, recebido: 1500, rendimentos: null, despesa_custeio: 300, despesa_capital: 0,
            despesa_sem_natureza: 200, despesa_total: 500, saldo_estimado: 1000 },
          pagamentos: [
            { data: "2024-05-10", documento_fiscal: "NF 123", fornecedor_cnpj: "12345678000195", fornecedor_nome: "Papelaria Ltda", descricao: "Material", natureza: "custeio", valor: 300 },
            { data: "2024-08-01", documento_fiscal: null, fornecedor_cnpj: null, fornecedor_nome: null, descricao: "Ventiladores", natureza: null, valor: 200 },
          ],
          checklist: [{ item: "ata", rotulo: "Ata", ok: true, detalhe: "ok" }],
        });
      }),
    );
    render(PrestacaoRelatorioPage);
    expect(await screen.findByRole("heading", { name: "Prestação de contas do PDDE — exercício 2024" })).toBeInTheDocument();
    expect(screen.getByText(/Não é o documento oficial/)).toBeInTheDocument();
    const dem = screen.getByRole("table", { name: "Demonstrativo da receita e da despesa" });
    expect(dem).toHaveTextContent(/Saldo do exercício anteriora preencher/);
    expect(dem).toHaveTextContent(/Saldo estimado a reprogramar ou devolverR\$\s*1\.000,00/);
    const pag = screen.getByRole("table", { name: "Relação de pagamentos" });
    expect(pag).toHaveTextContent("12.345.678/0001-95");
    expect(pag).toHaveTextContent(/Ventiladoresa preencherR\$/);
    expect(screen.getByRole("button", { name: "Imprimir ou salvar em PDF" })).toBeInTheDocument();
  });
});
