// A base visual (#1008): Secao, Resposta, ComoLer, Aviso e IndiceSecoes.
import { describe, it, expect, vi } from "vitest";
import { render, screen, fireEvent } from "@testing-library/svelte";
import { createRawSnippet } from "svelte";
import Secao from "./Secao.svelte";
import Resposta from "./Resposta.svelte";
import ComoLer from "./ComoLer.svelte";
import Aviso from "./Aviso.svelte";
import IndiceSecoes from "./IndiceSecoes.svelte";

const texto = (t) => createRawSnippet(() => ({ render: () => `<span>${t}</span>` }));

describe("Secao", () => {
  it("é uma região com título h2, sem botão quando não é recolhível", () => {
    render(Secao, { id: "matriculas", titulo: "Matrículas", children: texto("409 alunos") });
    expect(screen.getByRole("region", { name: "Matrículas" })).toHaveAttribute("id", "matriculas");
    expect(screen.getByRole("heading", { level: 2, name: "Matrículas" })).toBeInTheDocument();
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
    expect(screen.getByText("409 alunos")).toBeInTheDocument();
  });

  it("recolhida mostra o resumo e esconde o conteúdo; abre pelo botão", async () => {
    render(Secao, { id: "docentes", titulo: "Docentes", resumo: "18 docentes, 61% com formação na área.",
                    recolhivel: true, aberta: false, children: texto("tabela dos docentes") });
    const btn = screen.getByRole("button", { name: "Docentes" });
    expect(btn).toHaveAttribute("aria-expanded", "false");
    expect(screen.getByTestId("secao-docentes-resumo")).toHaveTextContent("18 docentes");
    expect(screen.queryByText("tabela dos docentes")).not.toBeInTheDocument();

    await fireEvent.click(btn);
    expect(btn).toHaveAttribute("aria-expanded", "true");
    expect(btn).toHaveAttribute("aria-controls", "docentes-corpo");
    expect(screen.getByText("tabela dos docentes")).toBeInTheDocument();
    expect(screen.queryByTestId("secao-docentes-resumo")).not.toBeInTheDocument();
  });

  it("nível 3 usa h3", () => {
    render(Secao, { id: "x", titulo: "Por turno", nivel: 3 });
    expect(screen.getByRole("heading", { level: 3, name: "Por turno" })).toBeInTheDocument();
  });
});

describe("Resposta", () => {
  it("diz a frase e os itens; quem pede ação tem o rótulo para leitor de tela", () => {
    render(Resposta, {
      frase: "A escola tem 2 coisas para resolver:",
      itens: [
        { texto: "uma foto do Mural fora do ar", acao: { rotulo: "Revisar", href: "/gestor/mural" } },
        { texto: "o plano de gestão está vigente", nivel: "emdia" },
      ],
    });
    expect(screen.getByRole("region", { name: "Resumo" })).toBeInTheDocument();
    expect(screen.getByTestId("resposta-frase")).toHaveTextContent("A escola tem 2 coisas para resolver:");
    const itens = screen.getAllByTestId("resposta-item");
    expect(itens).toHaveLength(2);
    expect(itens[0]).toHaveAttribute("data-nivel", "acao");
    expect(itens[0]).toHaveTextContent("Pede ação: uma foto do Mural fora do ar");
    expect(itens[1]).toHaveTextContent("Em dia: o plano de gestão está vigente");
    expect(screen.getByRole("link", { name: "Revisar" })).toHaveAttribute("href", "/gestor/mural");
  });

  it("sem itens, mostra o vazio", () => {
    render(Resposta, { frase: "A escola está em dia.", vazio: "Nada pede ação agora." });
    expect(screen.queryByTestId("resposta-item")).not.toBeInTheDocument();
    expect(screen.getByTestId("resposta-vazio")).toHaveTextContent("Nada pede ação agora.");
  });

  it("a ação pode ser um botão", async () => {
    const onclick = vi.fn();
    render(Resposta, { frase: "F", itens: [{ texto: "t", acao: { rotulo: "Confirmar", onclick } }] });
    await fireEvent.click(screen.getByRole("button", { name: "Confirmar" }));
    expect(onclick).toHaveBeenCalledOnce();
  });
});

describe("ComoLer", () => {
  it("é um details fechado com o título padrão", () => {
    render(ComoLer, { children: texto("O IDEB é a nota vezes a aprovação.") });
    const d = screen.getByTestId("como-ler");
    expect(d.tagName).toBe("DETAILS");
    expect(d.open).toBe(false);
    expect(d.querySelector("summary")).toHaveTextContent("Como ler este número");
  });

  it("aceita outro título e começar aberto", () => {
    render(ComoLer, { titulo: "De onde vem", aberto: true });
    const d = screen.getByTestId("como-ler");
    expect(d.open).toBe(true);
    expect(d.querySelector("summary")).toHaveTextContent("De onde vem");
  });
});

describe("Aviso", () => {
  it("ação é uma nota com o rótulo para leitor de tela", () => {
    render(Aviso, { nivel: "acao", children: texto("A secretaria ainda não confirmou esta conta.") });
    const a = screen.getByRole("note");
    expect(a).toHaveAttribute("data-nivel", "acao");
    expect(a).toHaveTextContent("Pede ação: A secretaria ainda não confirmou esta conta.");
  });

  it("o padrão é a nota, sem caixa", () => {
    render(Aviso, { children: texto("Dados do Censo 2025.") });
    const a = screen.getByTestId("aviso");
    expect(a.tagName).toBe("P");
    expect(a).toHaveAttribute("data-nivel", "nota");
    expect(screen.queryByRole("note")).not.toBeInTheDocument();
  });
});

describe("IndiceSecoes", () => {
  const secoes = [{ id: "a", rotulo: "Matrículas" }, { id: "b", rotulo: "Docentes" }];

  it("lista as âncoras e o seletor do celular", () => {
    render(IndiceSecoes, { secoes });
    const nav = screen.getByRole("navigation", { name: "Nesta página" });
    expect(nav).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Matrículas" })).toHaveAttribute("href", "#a");
    expect(screen.getByRole("combobox")).toBeInTheDocument();
    expect(screen.getAllByRole("option")).toHaveLength(3);
  });

  it("clicar marca a seção atual e rola até ela", async () => {
    const alvo = document.createElement("section");
    alvo.id = "b";
    alvo.scrollIntoView = vi.fn();
    document.body.appendChild(alvo);
    render(IndiceSecoes, { secoes });
    await fireEvent.click(screen.getByRole("link", { name: "Docentes" }));
    expect(alvo.scrollIntoView).toHaveBeenCalled();
    expect(screen.getByRole("link", { name: "Docentes" })).toHaveAttribute("aria-current", "location");
    alvo.remove();
  });

  it("sem seções não desenha nada", () => {
    render(IndiceSecoes, { secoes: [] });
    expect(screen.queryByRole("navigation")).not.toBeInTheDocument();
  });
});
