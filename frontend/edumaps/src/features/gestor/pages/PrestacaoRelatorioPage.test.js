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

  it("#841: as normas indicadas, com a procedência e a decisão; nunca 'base que autoriza'", async () => {
    const cit = (over) => ({ norma: "Resolução CD/FNDE nº 15/2021", norma_nome: "Resolução CD/FNDE nº 15/2021", norma_id: "pdde-15-2021",
      dispositivo: "Art. 4º, § 2º, II", texto: "É vedada … gastos com pessoal", data_ato: "2021-12-16", lida_em: "2026-12-09",
      norma_situacao: "vigente", url_oficial: "https://www.gov.br/fnde/r15.pdf", texto_sha256: "a".repeat(64), procedencia: "consulta", ...over });
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: INEP })),
      http.get(`/api/gestor/${INEP}/pdde/prestacao/relatorio`, () => HttpResponse.json({
        codigo_inep: INEP, escola: "A Escola", ano: 2024, aviso: "x",
        demonstrativo: { saldo_anterior: null, recebido: 0, rendimentos: null, despesa_custeio: 0, despesa_capital: 0,
          despesa_sem_natureza: 0, despesa_total: 0, saldo_estimado: null },
        pagamentos: [], checklist: [],
        normas: {
          aviso: "Trechos indicados por um método automático (diretrizes-v2) e confirmados ou não pelo gestor. Não substituem o parecer da EEx nem a análise do FNDE.",
          acoes: [
            { acao_id: 1, acao: "Pagar o vigia", situacao: "consultada", estado: "ha_vedacao", decisao: "seguir_apesar", motivo: "O conselho aprovou",
              reuniao: { titulo: "Conselho escolar", em: "2024-03-10" }, versao: "diretrizes-v2", consultada_em: "2024-02-01", texto_mudou: false, citados: [cit({})] },
            { acao_id: 2, acao: "Compra de giz", situacao: "consultada", estado: "ha_base", decisao: "confirmada", versao: "diretrizes-v2",
              consultada_em: "2024-02-02", texto_mudou: true, citados: [cit({ norma_id: "r", dispositivo: "Art. 2º", norma_situacao: "revogada", procedencia: "acervo_atual" })] },
            { acao_id: 3, acao: "Reforma da quadra", situacao: "sem_norma", estado: "nao_encontrei", versao: "diretrizes-v2", consultada_em: "2024-02-03", citados: [] },
            { acao_id: 4, acao: "Compra de livros", situacao: "nao_consultada", citados: [] },
          ],
        },
      })),
    );
    render(PrestacaoRelatorioPage);
    const sec = await screen.findByTestId("normas-indicadas");
    expect(sec).toHaveTextContent("Não substituem o parecer da EEx nem a análise do FNDE.");
    expect(sec).toHaveTextContent(/o sistema apontou vedação · seguiu apesar da vedação: O conselho aprovou/);
    expect(sec).toHaveTextContent("reunião: Conselho escolar (10/03/2024)");
    expect(sec).toHaveTextContent("Trecho indicado: Resolução CD/FNDE nº 15/2021, de 16/12/2021 — Art. 4º, § 2º, II");
    expect(sec).toHaveTextContent("lida em 09/12/2026");
    expect(sec).toHaveTextContent("(norma revogada)");
    expect(sec).toHaveTextContent("procedência do acervo atual");
    expect(sec).toHaveTextContent("(a descrição mudou depois da consulta)");
    expect(sec).toHaveTextContent("sem norma vigente para a destinação no exercício");
    expect(sec).toHaveTextContent(/Compra de livros\s*não consultada/);
    expect(sec).not.toHaveTextContent(/base que autoriza/i);
  });
});
