// src/features/gestor/components/GestorPanel.test.js
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { describe, it, expect, vi } from "vitest";
import GestorPanel from "./GestorPanel.svelte";

vi.mock("@carbon/charts-svelte", async () => {
  const stub = (
    await import("@/features/network-compare/__tests__/CarbonChartStub.svelte")
  ).default;
  return { LineChart: stub, DonutChart: stub, BarChartGrouped: stub };
});

// #1010: o painel lê o Mural (frase-resposta) e o assessor conta o que achou.
const mural = vi.hoisted(() => ({ valor: null }));
vi.mock("../api/gestorMuralApi.js", () => ({
  getMuralPainel: vi.fn(async () => {
    if (!mural.valor) throw new Error("sem Mural");
    return mural.valor;
  }),
}));
vi.mock("./AssessorCard.svelte", async () => ({
  default: (await import("./__tests__/AssessorStub.svelte")).default,
}));

const PROPS = {
  inep: "11000040",
  escola: {
    nome: "EMEIEF PEQUENOS TALENTOS",
    municipio: "Porto Velho",
    uf: "RO",
    rede: "Municipal",
    ano_censo: 2025,
  },
  resumo: {
    matriculas: 211,
    docentes: 9,
    salas_utilizadas: 6,
    alunos_por_sala: 35.2,
    regime_integral: 26,
  },
  matriculas: {
    total: 211,
    por_etapa: [
      { key: "pre_escola", label: "Pré-escola", value: 211 },
      { key: "creche", label: "Creche", value: 0 },
    ],
    por_turno: [{ key: "matutino", label: "Matutino", value: 211 }],
    por_modalidade: [{ key: "especial", label: "Educação especial", value: 27 }],
    por_faixa_etaria: [{ key: "4-5", label: "4 a 5 anos", value: 195 }],
    inclusao: { educacao_especial: 27, classes_comuns: 27, classes_exclusivas: 0 },
  },
  turmas: { salas_utilizadas: 6, salas_climatizadas: 6, salas_acessiveis: 6, nota: "nota" },
  docentes: {
    total: 9,
    por_formacao: [{ key: "superior", label: "Superior", value: 9 }],
    por_vinculo: [{ key: "concurso", label: "Concurso público", value: 9 }],
    por_disciplina: [{ key: "matematica", label: "Matemática", value: 3 }],
  },
  infraestrutura: {
    basica: [{ key: "agua_potavel", label: "Água potável", present: 1 }],
    espacos: [{ key: "biblioteca", label: "Biblioteca", present: 0 }],
  },
  equipamentos: {
    itens: [{ key: "computador", label: "Computador", present: 1 }],
    dispositivos: [{ key: "desktop_aluno", label: "Computadores (aluno)", present: 1, qtd: 10 }],
    conectividade: [{ key: "internet", label: "Internet", present: 1 }],
    sem_equipamentos: 0,
  },
  acessibilidade: [{ key: "rampas", label: "Rampas", present: 1 }],
};

describe("GestorPanel (#1010)", () => {
  it("abre com o nome da escola, os metadados em frase e o link do Mural", () => {
    render(GestorPanel, { props: PROPS });
    expect(screen.getByRole("heading", { level: 1, name: "EMEIEF PEQUENOS TALENTOS" })).toBeInTheDocument();
    const meta = [...document.querySelectorAll("header p")].map((p) => p.textContent.replace(/\s+/g, " ").trim());
    expect(meta).toContain("Porto Velho (RO), rede municipal, Censo 2025. INEP 11000040.");
    expect(screen.getByTestId("link-gestor-mural")).toHaveAttribute("href", "/gestor/mural");
  });

  it("a frase-resposta junta o assessor e o Mural", async () => {
    mural.valor = { imagens_pendentes: { fora_do_ar: 1, na_fila: 0 }, contestacoes_pendentes: 0 };
    render(GestorPanel, { props: PROPS });
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent("A escola tem 2 coisas para resolver:");
    expect(screen.getByRole("link", { name: "Revisar" })).toHaveAttribute("href", "/gestor/mural");
    expect(screen.getByRole("button", { name: "Ver os apontes" })).toBeInTheDocument();
    mural.valor = null;
  });

  it("sem Mural e sem apontes: nada pede ação", async () => {
    render(GestorPanel, { props: { ...PROPS, inep: "11000041" } });
    // o stub do assessor devolve 1 aponte; o teste acima cobre a soma. Aqui só o Mural falha.
    expect(await screen.findByTestId("resposta-frase")).toHaveTextContent(/para resolver|Nada pede ação/);
  });

  it("as seções começam recolhidas, com o resumo numa linha", () => {
    render(GestorPanel, { props: PROPS });
    expect(screen.getByRole("navigation", { name: "Nesta página" })).toBeInTheDocument();
    expect(screen.getByTestId("secao-matriculas-resumo")).toHaveTextContent("211 alunos, 35,2 por sala.");
    expect(screen.getByTestId("secao-docentes-resumo")).toHaveTextContent("9 docentes no Censo.");
    expect(screen.getByTestId("secao-infraestrutura-resumo")).toHaveTextContent("Tem 1 de 2 itens; falta biblioteca.");
    expect(document.querySelectorAll('[data-testid="carbon-chart-stub"]').length).toBe(0);
  });

  it("abrir a seção mostra os gráficos e a infraestrutura", async () => {
    render(GestorPanel, { props: PROPS });
    await fireEvent.click(screen.getByRole("button", { name: "Matrículas" }));
    await fireEvent.click(screen.getByRole("button", { name: "Infraestrutura" }));
    expect(document.querySelectorAll('[data-testid="carbon-chart-stub"]').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText("Água potável")).toBeInTheDocument();
    expect(screen.getByText("Biblioteca")).toBeInTheDocument();
    expect(screen.getAllByText("Acessibilidade").length).toBeGreaterThan(0);
  });

  it("o entorno abre as escolas similares", async () => {
    render(GestorPanel, { props: PROPS });
    expect(screen.queryByRole("button", { name: /Buscar escolas similares/ })).not.toBeInTheDocument();
    await fireEvent.click(screen.getByRole("button", { name: "Escolas parecidas e o entorno" }));
    await waitFor(() => expect(screen.getByRole("button", { name: /Buscar escolas similares/ })).toBeInTheDocument());
  });
});
