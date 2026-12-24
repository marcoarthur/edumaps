import { describe, it, expect, beforeEach } from "vitest";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";
import { render, screen, fireEvent, waitFor, within } from "@testing-library/svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";
import RedeDinheiroPage from "./RedeDinheiroPage.svelte";
import RedeDinheiroCartao from "../components/RedeDinheiroCartao.svelte";

describe("RedeDinheiroPage (#719)", () => {
  beforeEach(() => {
    localStorage.clear();
    setSessaoToken(REDE_TOKEN);
    setApiToken(REDE_TOKEN);
  });

  it("os totais, as escolas com alertas, os blocos do PDDE e da manutenção e as UEx sem escola", async () => {
    render(RedeDinheiroPage);
    const tot = await screen.findByRole("table", { name: /Repasses da rede Municipal/ });
    expect(tot).toHaveTextContent(/Complementação da União ao Fundeb/);   // #744: o rótulo, não o código
    expect(tot).toHaveTextContent(/Outra ação de educação \(código 00VI\)/);
    expect(tot).not.toHaveTextContent(/ACAO_00VI/);
    expect(tot).toHaveTextContent(/R\$\s*1\.100,00/);
    const esc = screen.getByRole("table", { name: "Escolas da rede" });
    expect(within(esc).getByText("EMEF Rede Um")).toBeInTheDocument();
    expect(esc).toHaveTextContent(/parcela depois do calendário, inadimplente, pendência no FNDE/);
    expect(esc).toHaveTextContent("PDDE: Inadimplente · há pendência da escola (UEx), exercício 2025");   // #762
    expect(screen.getByText(/1 de 2 escolas com algum alerta/)).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Prestação de contas do PDDE" })).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Manutenção das escolas" })).toBeInTheDocument();
    expect(screen.getByText(/1 UEx sem escola/)).toBeInTheDocument();
    // #761: quem não acompanha o PDDE no plano não tem saldo (não é o recebido inteiro)
    const dois = within(esc).getByText("EMEF Rede Dois").closest("tr");
    expect(within(dois).getByText("não acompanhado")).toBeInTheDocument();
    expect(screen.getByTestId("resumo-saldo")).toHaveTextContent(/Saldo estimado das 1 escola\(s\) que acompanham o PDDE no plano: R\$\s*300,00\s*· 1 escola\(s\) sem acompanhamento/);
    expect(screen.getByText(/1 escola\(s\) não registram ações do PDDE no plano/)).toBeInTheDocument();
  });

  it("#1067: o ano aberto dos repasses diz até que mês vai, no cabeçalho da coluna", async () => {
    const T = { tp_dependencia: 3, co_municipio: 1100015, municipio: "ALTA FLORESTA D'OESTE", dependencia: "Municipal", fonte: "cgu_municipio", nota: "n",
      linhas: [{ ano: 2025, programa: "PNAE", valor: 10 }, { ano: 2026, programa: "PNAE", valor: 5 }],
      cobertura: [{ ano: 2025, ate_mes: 12, completo: true, mes_parcial: false }, { ano: 2026, ate_mes: 11, completo: false, mes_parcial: false }] };
    server.use(http.get("/api/rede/dinheiro", () => HttpResponse.json({ ano: 2025, n_escolas: 0, n_com_alerta: 0, vinculos: [], escolas: [], nao_ligadas: [], totais: [T] })));
    render(RedeDinheiroPage);
    const tot = await screen.findByRole("table", { name: /Repasses da rede Municipal/ });
    const ate = within(tot).getAllByTestId("repasse-ate");
    expect(ate).toHaveLength(1);
    expect(ate[0]).toHaveTextContent("até novembro");
    expect(within(tot).getByRole("columnheader", { name: /2026/ })).toHaveTextContent("2026até novembro");
  });

  it("o filtro 'só com alerta' e a busca refazem a lista", async () => {
    render(RedeDinheiroPage);
    const esc = await screen.findByRole("table", { name: "Escolas da rede" });
    expect(within(esc).getByText("EMEF Rede Dois")).toBeInTheDocument();
    await fireEvent.click(screen.getByLabelText("Só com alerta"));
    await waitFor(() => expect(within(screen.getByRole("table", { name: "Escolas da rede" })).queryByText("EMEF Rede Dois")).not.toBeInTheDocument());
    await fireEvent.click(screen.getByLabelText("Só com alerta"));
    await fireEvent.input(screen.getByLabelText("Escola ou INEP"), { target: { value: "dois" } });
    await waitFor(() => expect(within(screen.getByRole("table", { name: "Escolas da rede" })).queryByText("EMEF Rede Um")).not.toBeInTheDocument());
  });

  it("o cartão do painel resume e leva à página", async () => {
    render(RedeDinheiroCartao);
    const c = await screen.findByLabelText("O dinheiro da rede");
    expect(c).toHaveTextContent(/R\$\s*800,00/);
    expect(c).toHaveTextContent(/1 de 2 escolas com alerta · 1 UEx sem escola ligada/);
    expect(c).toHaveTextContent(/2 alerta\(s\) na execução orçamentária da educação/);
    expect(c).toHaveTextContent(/1 mínimo\(s\) legal\(is\) declarado\(s\) abaixo do legal/);
    expect(within(c).getByRole("link", { name: "Ver o dinheiro da rede" })).toHaveAttribute("href", "/rede/dinheiro");
  });
});
