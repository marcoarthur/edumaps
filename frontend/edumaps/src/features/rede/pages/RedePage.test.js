// src/features/rede/pages/RedePage.test.js — painel da rede (#394, #396).
import { describe, it, expect, beforeEach, afterEach } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import RedePage from "./RedePage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN } from "@/features/gestor/mocks/fixtures.js";
import { REDE_TOKEN } from "../mocks/redeFixtures.js";

const entrarCom = (token) => {
  setSessaoToken(token);
  setApiToken(token);
};
const linha = (nome) => screen.getByText(nome).closest("tr");
const ordemDasEscolas = () =>
  within(within(screen.getByLabelText("Escolas da rede")).getByRole("table")).getAllByRole("row").slice(1).map((r) => r.querySelector("td p")?.textContent);

// #1011: o dinheiro começa recolhido
const abrirDinheiro = async () =>
  fireEvent.click(await within(await screen.findByTestId("secao-dinheiro")).findByRole("button", { name: "O dinheiro da rede" }));

describe("RedePage (painel da rede)", () => {
  beforeEach(() => window.localStorage.clear());
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
  });

  it("mostra a conta, os totais e os planos por escola", async () => {
    entrarCom(REDE_TOKEN);
    render(RedePage);
    expect(await screen.findByRole("heading", { level: 1, name: "Rede municipal de Alta Floresta D'Oeste (RO)" })).toBeInTheDocument();
    expect(screen.getByText(/^Técnica da Rede/)).toBeInTheDocument();
    expect(await screen.findByTestId("rede-totais")).toHaveTextContent(/e 1 sem; 1 ação atrasada\./);

    const p = within(linha("EMEF Pioneiros"));
    expect(p.getByText("Plano de ação 2026")).toBeInTheDocument();
    expect(p.getByText("40%")).toBeInTheDocument();
    expect(p.getByText("1 de 2 meta(s) medida(s)")).toBeInTheDocument();
    expect(p.getByRole("link", { name: "Relatório de EMEF Pioneiros" }))
      .toHaveAttribute("href", "/rede/escolas/11000040/planos/1/relatorio");

    expect(within(linha("EMEI Pequeno Príncipe")).getByText(/Sem plano vigente \(1 plano\(s\) em rascunho ou encerrado\)/)).toBeInTheDocument();
    const r = within(linha("EMEF Rio Novo"));
    expect(r.getByText("Sem metas medidas")).toBeInTheDocument();
    expect(r.getByText(/2 planos vigentes; mostra o mais recente/)).toBeInTheDocument();
    expect(screen.queryByText("0%")).not.toBeInTheDocument();
  });

  it("filtra e ordena para achar quem precisa de apoio", async () => {
    entrarCom(REDE_TOKEN);
    render(RedePage);
    await screen.findByText("EMEF Pioneiros");
    await fireEvent.change(screen.getByLabelText("Mostrar"), { target: { value: "sem_plano" } });
    expect(ordemDasEscolas()).toEqual(["EMEI Pequeno Príncipe"]);
    await fireEvent.change(screen.getByLabelText("Mostrar"), { target: { value: "atrasadas" } });
    expect(ordemDasEscolas()).toEqual(["EMEF Pioneiros"]);
    await fireEvent.change(screen.getByLabelText("Mostrar"), { target: { value: "sem_andamento" } });
    expect(ordemDasEscolas()).toEqual(["EMEF Rio Novo"]);
    await fireEvent.change(screen.getByLabelText("Mostrar"), { target: { value: "todas" } });
    await fireEvent.change(screen.getByLabelText("Ordenar por"), { target: { value: "andamento" } });
    expect(ordemDasEscolas()).toEqual(["EMEI Pequeno Príncipe", "EMEF Rio Novo", "EMEF Pioneiros"]);
    await fireEvent.change(screen.getByLabelText("Ordenar por"), { target: { value: "atrasadas" } });
    expect(ordemDasEscolas()[0]).toBe("EMEF Pioneiros");
    expect(screen.getByText("3 de 3 escola(s)")).toBeInTheDocument();
  });

  it("mostra o custo por fonte, consolidado e por escola, com os encerrados à parte (#398)", async () => {
    entrarCom(REDE_TOKEN);
    render(RedePage);
    await abrirDinheiro();
    const consolidado = within(await screen.findByRole("table", { name: "Custo consolidado da rede" }));
    const pdde = within(consolidado.getByText("PDDE").closest("tr"));
    expect(pdde.getByText(/1\.500,00/)).toBeInTheDocument();
    expect(pdde.getByText(/900,00/)).toBeInTheDocument();
    const total = within(consolidado.getByText("Total da rede").closest("tr"));
    expect(total.getByText(/4\.700,00/)).toBeInTheDocument();
    expect(screen.getByText(/2 de 2 escola\(s\) com plano vigente informaram custo/)).toBeInTheDocument();
    expect(screen.getByLabelText("Planos encerrados")).toHaveTextContent(/1 em 1 escola\(s\)/);

    expect(screen.queryByRole("table", { name: "Custo por escola" })).not.toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Ver por escola" }));
    const porEscola = within(screen.getByRole("table", { name: "Custo por escola" }));
    const rio = within(porEscola.getByText("EMEF Rio Novo").closest("tr"));
    expect(rio.getByText("—")).toBeInTheDocument(); // executado sem valor: nunca R$ 0
    expect(porEscola.getByRole("link", { name: "Custos no relatório de EMEF Pioneiros" }))
      .toHaveAttribute("href", "/rede/escolas/11000040/planos/1/relatorio");
    expect(screen.queryByText(/R\$\s*0,00/)).not.toBeInTheDocument();
  });

  it("filtra os custos da rede pelo exercício (#404)", async () => {
    entrarCom(REDE_TOKEN);
    render(RedePage);
    const consolidado = () => within(screen.getByRole("table", { name: "Custo consolidado da rede" }));
    await abrirDinheiro();
    expect((await screen.findByRole("table", { name: "Custo consolidado da rede" }))).toHaveTextContent("Fundeb");
    await fireEvent.change(screen.getByLabelText("Exercício"), { target: { value: "2026" } });
    expect(await screen.findByRole("heading", { name: "Custo por fonte de recurso — exercício 2026" })).toBeInTheDocument();
    expect(consolidado().queryByText("Fundeb")).not.toBeInTheDocument();
    expect(screen.getByText(/1 ação\(ões\) sem prazo, fora do exercício/)).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Ver por escola" }));
    const rio = within(within(screen.getByRole("table", { name: "Custo por escola" })).getByText("EMEF Rio Novo").closest("tr"));
    expect(rio.getAllByText("—").length).toBe(2); // sem previsto nem executado no ano: nunca R$ 0
    expect(screen.queryByText(/R\$\s*0,00/)).not.toBeInTheDocument();
    // a tabela das escolas do painel não muda
    expect(screen.getByText("3 de 3 escola(s)")).toBeInTheDocument();
  });

  it("diz no alto o que pede atenção e filtra as escolas pelo link (#1011)", async () => {
    entrarCom(REDE_TOKEN);
    render(RedePage);
    const frase = await screen.findByTestId("resposta-frase");
    expect(frase).toHaveTextContent(/A rede tem \d+ coisas? para acompanhar:/);
    const semPlano = screen.getAllByTestId("resposta-item").find((i) => /sem plano de gestão vigente/.test(i.textContent));
    await fireEvent.click(within(semPlano).getByRole("button", { name: "Ver quais" }));
    expect(screen.getByLabelText("Mostrar")).toHaveValue("sem_plano");
    expect(ordemDasEscolas()).toEqual(["EMEI Pequeno Príncipe"]);
    // as contas, o Mural e as formações moram em páginas próprias
    const nav = within(screen.getByTestId("rede-paginas"));
    expect(nav.getByRole("link", { name: "O Mural das escolas" })).toHaveAttribute("href", "/rede/mural");
    expect(nav.getByRole("link", { name: "As contas das escolas" })).toHaveAttribute("href", "/rede/escolas");
    expect(screen.queryByTestId("contas-totais")).not.toBeInTheDocument();
  });

  it("conta de escola ou admin vê o aviso, sem dado da rede", async () => {
    entrarCom(SESSION_TOKEN);
    render(RedePage);
    expect(await screen.findByText(/Esta página é das contas de rede/)).toBeInTheDocument();
    expect(screen.queryByRole("table")).not.toBeInTheDocument();
  });

  it("sem sessão pede login", async () => {
    render(RedePage);
    expect(await screen.findByText("Entre com a conta da rede.")).toBeInTheDocument();
  });
});

// #1131 (TG-01): o roteiro do painel da rede aponta para o markup real
import { waitFor as esperar } from "@testing-library/svelte";
import { seletorDoAlvo } from "@/shared/tour/tourManager.svelte.js";
import tourRede from "@/shared/tour/tours/painelRede.js";

describe("tour painel-rede × markup (#1131)", () => {
  afterEach(() => { clearSessaoToken(); setApiToken(null); });
  it("com a conta da rede: prontoQuando e todos os alvos existem", async () => {
    entrarCom(REDE_TOKEN);
    const { container } = render(RedePage);
    await esperar(() => expect(container.querySelector(seletorDoAlvo(tourRede.prontoQuando))).not.toBeNull(), { timeout: 5000 });
    await screen.findByTestId("rede-totais");
    const faltando = tourRede.passos.map((p) => p.alvo).filter((a) => !container.querySelector(seletorDoAlvo(a)));
    expect(faltando).toEqual([]);
  });
});
