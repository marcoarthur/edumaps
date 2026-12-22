// src/features/rede/pages/RedeDocumentoPage.test.js — documento da rede (#405).
import { describe, it, expect, beforeEach, afterEach, vi } from "vitest";
import { render, screen, within, fireEvent } from "@testing-library/svelte";
import RedeDocumentoPage from "./RedeDocumentoPage.svelte";
import { setApiToken } from "@/shared/api/client.js";
import { setSessaoToken, clearSessaoToken } from "@/features/gestor/utils/gestorSession.js";
import { SESSION_TOKEN } from "@/features/gestor/mocks/fixtures.js";
import { REDE_TOKEN, REDE_PAINEL } from "../mocks/redeFixtures.js";
import { http, HttpResponse } from "msw";
import { server } from "../../../mocks/server.js";

const entrarCom = (t) => {
  setSessaoToken(t);
  setApiToken(t);
};

describe("RedeDocumentoPage", () => {
  beforeEach(() => {
    window.localStorage.clear();
    window.history.replaceState(null, "", "/rede/documento");
  });
  afterEach(() => {
    clearSessaoToken();
    setApiToken(null);
    vi.restoreAllMocks();
  });

  it("junta resumo, escolas, custos e metas comparáveis, com o cargo e sem o nome", async () => {
    entrarCom(REDE_TOKEN);
    render(RedeDocumentoPage);
    const doc = within(await screen.findByRole("article", { name: "Documento da rede" }));
    expect(doc.getByRole("heading", { name: "Acompanhamento dos planos de gestão da rede" })).toBeInTheDocument();
    expect(doc.getByText("Rede municipal · Alta Floresta D'Oeste/RO")).toBeInTheDocument();
    expect(doc.getByText(/Emitido em \d{2}\/\d{2}\/\d{4} às \d{2}:\d{2} · por: Técnica pedagógica/)).toBeInTheDocument();
    expect(doc.queryByText(/Técnica da Rede/)).not.toBeInTheDocument();
    expect(doc.queryByText(/tecnica@prefeitura/)).not.toBeInTheDocument();

    expect(doc.getByText("Sem plano vigente").nextElementSibling).toHaveTextContent("1");
    const escolas = within(doc.getByRole("table", { name: "Escolas e planos" }));
    expect(escolas.getAllByRole("row")).toHaveLength(4);
    expect(escolas.getByText("Sem metas medidas")).toBeInTheDocument();
    expect(escolas.getByText(/Sem plano vigente \(1 plano\(s\) em rascunho ou encerrado\)/)).toBeInTheDocument();

    // custos: a tabela por escola já aberta, sem o botão
    expect(doc.getByRole("table", { name: "Custo consolidado da rede" })).toBeInTheDocument();
    expect(doc.getByRole("table", { name: "Custo por escola" })).toBeInTheDocument();
    expect(doc.queryByRole("button", { name: "Ver por escola" })).not.toBeInTheDocument();

    const metas = within(doc.getByRole("table", { name: "Metas comparáveis" }));
    expect(metas.getByText("IDEB — anos iniciais").closest("tr")).toHaveTextContent(/1 de 2.*40%/);
    expect(doc.getByText(/meta\(s\) manual\(is\) em 1 escola\(s\) não entram na/)).toBeInTheDocument();
    expect(doc.queryByText("0%")).not.toBeInTheDocument();
    expect(doc.queryByText(/R\$\s*0,00/)).not.toBeInTheDocument();

    // #763: o dinheiro da educação na mesma folha
    const din = within(await screen.findByTestId("doc-dinheiro"));
    expect(din.getByRole("heading", { name: "O dinheiro da educação" })).toBeInTheDocument();
    expect(await din.findByRole("table", { name: "Escolas com pendência no FNDE" })).toBeInTheDocument();
  });

  it("filtra os custos pelo exercício e imprime", async () => {
    entrarCom(REDE_TOKEN);
    const print = vi.spyOn(window, "print").mockImplementation(() => {});
    render(RedeDocumentoPage);
    await screen.findByRole("article", { name: "Documento da rede" });
    await fireEvent.change(screen.getByLabelText("Exercício"), { target: { value: "2026" } });
    expect(await screen.findByRole("heading", { name: "Custo por fonte de recurso — exercício 2026" })).toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Imprimir / salvar PDF" }));
    expect(print).toHaveBeenCalled();
  });

  // #902 (CS-02) e #903 (CS-03)
  it("para o conselho: abre pelo dinheiro e pelas matrículas; os planos só das escolas com plano", async () => {
    entrarCom(REDE_TOKEN);
    render(RedeDocumentoPage);
    await screen.findByRole("article", { name: "Documento da rede" });
    await fireEvent.click(screen.getByTestId("doc-modo-conselho"));
    expect(window.location.search).toBe("?para=conselho");
    const doc = within(screen.getByRole("article", { name: "Documento da rede" }));
    expect(doc.getByRole("heading", { name: "A educação da rede: documento para o conselho" })).toBeInTheDocument();
    const din = screen.getByTestId("doc-dinheiro");
    const mat = screen.getByTestId("doc-matriculas");
    const tab = doc.getByRole("table", { name: "Escolas e planos" });
    expect(din.compareDocumentPosition(mat) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(mat.compareDocumentPosition(tab) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(within(tab).getAllByRole("row")).toHaveLength(3);
    expect(within(tab).queryByText(/Sem plano vigente/)).not.toBeInTheDocument();
    expect(doc.getByTestId("doc-sem-plano")).toHaveTextContent("1 de 3 escolas sem plano vigente (fora da lista).");
    expect(await within(mat).findByText(/Educação básica \(total\)/)).toBeInTheDocument();
    // #1004 (GM-03): as fotos do Mural, só os totais da rede
    const mural = screen.getByTestId("doc-mural");
    expect(await within(mural).findByRole("table", { name: "Os pedidos de retirada das fotos do Mural" })).toBeInTheDocument();
    expect(mural).toHaveTextContent("As fotos do Mural em 2026");
    expect(mural).toHaveTextContent(/Pedidos de retirada recebidos\s*5 sobre 3 fotos/);
    expect(mural).toHaveTextContent(/Mantidas ou repostas pela secretaria\s*2 pedidos/);
    expect(mural).toHaveTextContent(/Ainda sem decisão\s*1 pedido(?!s)/);
    expect(mural).toHaveTextContent("a secretaria decide por último");
    expect(mural).not.toHaveTextContent(/EMEF|INEP/);
    // #1043 (OE-02): a autoavaliação das escolas, só os totais da rede
    const aval = screen.getByTestId("doc-autoavaliacao");
    expect(await within(aval).findByRole("table", { name: "A autoavaliação participativa das escolas" })).toBeInTheDocument();
    expect(aval).toHaveTextContent("A autoavaliação das escolas em 2026");
    expect(aval).toHaveTextContent(/Escolas que concluíram a autoavaliação\s*5 de 8 escolas com conta confirmada/);
    expect(aval).toHaveTextContent(/Ainda registrando\s*2 escolas/);
    expect(aval).toHaveTextContent(/Problemas encaminhados à secretaria\s*7 problemas, de 3 escolas/);
    expect(aval).toHaveTextContent("4 escolas da rede ainda não têm conta confirmada.");
    expect(aval).not.toHaveTextContent(/EMEF|INEP|verde|vermelho|amarelo/);

    await fireEvent.click(screen.getByTestId("doc-modo-planos"));
    expect(window.location.search).toBe("");
    const tab2 = screen.getByRole("table", { name: "Escolas e planos" });
    expect(within(tab2).getAllByRole("row")).toHaveLength(4);
    expect(tab2.compareDocumentPosition(screen.getByTestId("doc-dinheiro")) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(screen.getByTestId("doc-matriculas")).toBeInTheDocument();
    expect(screen.queryByTestId("doc-mural")).not.toBeInTheDocument();
    expect(screen.queryByTestId("doc-autoavaliacao")).not.toBeInTheDocument();
  });

  it("rede sem nenhum plano vigente: uma linha no lugar da lista, também pela URL", async () => {
    entrarCom(REDE_TOKEN);
    window.history.replaceState(null, "", "/rede/documento?para=conselho");
    const sem = { ...REDE_PAINEL, totais: { ...REDE_PAINEL.totais, com_plano_vigente: 0, sem_plano_vigente: REDE_PAINEL.escolas.length },
      escolas: REDE_PAINEL.escolas.map((e) => ({ ...e, plano: null })) };
    server.use(http.get("/api/rede/painel", () => HttpResponse.json(sem)));
    render(RedeDocumentoPage);
    const doc = within(await screen.findByRole("article", { name: "Documento da rede" }));
    expect(doc.getByRole("heading", { name: "A educação da rede: documento para o conselho" })).toBeInTheDocument();
    expect(doc.getByTestId("doc-sem-plano")).toHaveTextContent(`0 de ${sem.totais.escolas} escolas com plano vigente.`);
    expect(doc.queryByRole("table", { name: "Escolas e planos" })).not.toBeInTheDocument();
  });

  it("conta de escola vê o aviso, sem dado da rede", async () => {
    entrarCom(SESSION_TOKEN);
    render(RedeDocumentoPage);
    expect(await screen.findByText(/Esta página é das contas de rede/)).toBeInTheDocument();
    expect(screen.queryByRole("article")).not.toBeInTheDocument();
  });
});
