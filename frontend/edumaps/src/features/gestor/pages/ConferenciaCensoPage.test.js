// #1030 (rodada OP, OP-04): a conferência do Censo da escola.
import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import ConferenciaCensoPage from "./ConferenciaCensoPage.svelte";

const DADOS = {
  escola: { cod_inep: 52091627, nome: "Escola Teste" },
  atual: 2025, anterior: 2024, sem_dados: 0, tem_anterior: 1, tem_atual: 1, situacao: "em atividade",
  proximo_censo: { ano: 2027, data_referencia: "2027-05-26" },
  regra: { queda_pct: 20, queda_minima: 10 },
  avisos: [
    { chave: "qt_mat_bas", tipo: "queda", texto: "A matrícula total caiu de 200 para 150 (−25%), de 2024 para 2025." },
    { chave: "agua_potavel", tipo: "infraestrutura", texto: "Água potável: tinha em 2024 e não tem em 2025." },
  ],
  matriculas: [
    { chave: "qt_mat_bas", rotulo: "Total da educação básica", anterior: 200, atual: 150, diferenca: -50, variacao_pct: -25, forte: 1 },
    { chave: "qt_mat_fund_ai", rotulo: "Ensino fundamental, anos iniciais", anterior: 140, atual: 120, diferenca: -20, variacao_pct: -14.3, forte: 0 },
  ],
  quantidades: [{ chave: "docentes", rotulo: "Docentes", anterior: 20, atual: 18, diferenca: -2, variacao_pct: -10 }],
  infraestrutura: [
    { chave: "agua_potavel", rotulo: "Água potável", anterior: 1, atual: 0, mudou: "sumiu", essencial: 1, forte: 1 },
    { chave: "biblioteca", rotulo: "Biblioteca", anterior: 1, atual: 0, mudou: "sumiu", essencial: 0, forte: 0 },
    { chave: "energia", rotulo: "Energia elétrica", anterior: 0, atual: 1, mudou: "apareceu", essencial: 1, forte: 0 },
  ],
};

describe("ConferenciaCensoPage (#1030)", () => {
  beforeEach(() => {
    server.use(
      http.get("/api/gestor/me", () => HttpResponse.json({ id: 1, cod_inep: 52091627, access_role: "gestor" })),
      http.get("/api/gestor/:inep/censo", () => HttpResponse.json(DADOS)),
    );
  });

  it("abre com as mudanças fortes e a data de referência", async () => {
    render(ConferenciaCensoPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("2 mudanças fortes de 2024 para 2025 para conferir antes do Educacenso:");
    const itens = screen.getAllByTestId("resposta-item");
    expect(itens[0]).toHaveTextContent("A matrícula total caiu de 200 para 150 (−25%)");
    expect(itens[2]).toHaveTextContent("Data de referência do Censo 2027: quarta, 26 de maio de 2027.");
  });

  it("as matrículas abertas, com o Conferir em texto; o resto recolhido com resumo", async () => {
    render(ConferenciaCensoPage);
    const tab = await screen.findByTestId("conferencia-matriculas");
    const linhas = within(tab).getAllByTestId("conferencia-linha");
    expect(linhas[0]).toHaveAttribute("data-forte", "1");
    expect(linhas[0]).toHaveTextContent("Conferir");
    expect(linhas[0]).toHaveTextContent("−50 (−25%)");
    expect(linhas[1]).not.toHaveTextContent("Conferir");
    expect(screen.getByTestId("secao-cc-infra-resumo")).toHaveTextContent("3 itens mudaram de um ano para o outro.");
    expect(screen.queryByTestId("conferencia-infra")).toBeNull();
  });

  it("a infraestrutura: o essencial pede conferência; o resto diz o que mudou", async () => {
    render(ConferenciaCensoPage);
    await screen.findByTestId("conferencia-matriculas");
    await fireEvent.click(screen.getByRole("button", { name: /Infraestrutura/ }));
    const itens = screen.getAllByTestId("conferencia-item");
    expect(itens[0]).toHaveTextContent(/Água potável\s*Tem\s*Não tem\s*.*Conferir/);
    expect(itens[1]).toHaveTextContent("Deixou de ter");
    expect(itens[2]).toHaveTextContent("Passou a ter");
  });

  it("imprimir abre todas as seções", async () => {
    const print = vi.spyOn(window, "print").mockImplementation(() => {});
    render(ConferenciaCensoPage);
    await screen.findByTestId("conferencia-matriculas");
    await fireEvent.click(screen.getByTestId("conferencia-imprimir"));
    expect(print).toHaveBeenCalled();
    expect(screen.getByTestId("conferencia-infra")).toBeInTheDocument();
    expect(screen.getByTestId("conferencia-quantidades")).toBeInTheDocument();
    print.mockRestore();
  });

  it("a escola fora do Censo publicado", async () => {
    server.use(http.get("/api/gestor/:inep/censo", () => HttpResponse.json({ ...DADOS, sem_dados: 1, avisos: [], matriculas: [], quantidades: [], infraestrutura: [] })));
    render(ConferenciaCensoPage);
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("A escola não aparece no Censo 2025 publicado pelo INEP.");
    expect(screen.queryByTestId("conferencia-matriculas")).toBeNull();
    expect(screen.queryByTestId("conferencia-imprimir")).toBeNull();
  });

  it("a conta de outra escola recebe o recado", async () => {
    server.use(http.get("/api/gestor/:inep/censo", () => HttpResponse.json({ error: "x" }, { status: 403 })));
    render(ConferenciaCensoPage);
    expect(await screen.findByText("Esta página é da conta da escola.")).toBeInTheDocument();
  });
});
