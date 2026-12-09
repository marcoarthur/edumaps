// #809 (DV-03): no painel público da escola, as crianças da idade do
// município ao lado da escola e da rede (creche e pré), com as próximas na pré.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import MatriculasEvolucao from "../components/MatriculasEvolucao.svelte";
import { textoGeracaoEscola, geracaoDaEscola } from "./matriculasRedes.js";

const v = (n, pct) => ({ de: 2023, ate: 2025, n, pct });
const anos = (a, b, c) => [{ ano: 2023, total: a }, { ano: 2024, total: b }, { ano: 2025, total: c }];
const ESCOLA = {
  edicoes: [2023, 2024, 2025], fonte: "Censo Escolar (INEP)", base_min: 30, etapas: [
    { etapa: "total", rotulo: "Educação básica (total)", anos: anos(237, 234, 229), variacao: v(-8, -3.4) },
    { etapa: "creche", rotulo: "Creche", anos: anos(104, 105, 130), variacao: v(26, 25) },
    { etapa: "pre_escola", rotulo: "Pré-escola", anos: anos(133, 129, 99), variacao: v(-34, -25.6) },
    { etapa: "anos_iniciais", rotulo: "Anos iniciais", anos: anos(0, 0, 0), variacao: null, variacao_motivo: "sem_edicao_anterior" },
  ],
  rede: { rede: "municipal", rotulo: "rede municipal de Taubaté", etapas: [
    { etapa: "total", variacao: v(-1826, -4.4) }, { etapa: "creche", variacao: v(124, 2.2) }, { etapa: "pre_escola", variacao: v(-340, -5.7) }] },
  geracao: {
    municipio: { codigo_ibge: 3554102, nome: "Taubaté" }, fonte: "SINASC (DATASUS)", aviso: "O nascido vivo não é o morador de hoje.",
    etapas: {
      pre_escola: { anos: anos(7939, 7800, 7295), variacao: v(-644, -8.1), preliminar: false,
        proximas: [{ ano: 2026, total: 6962 }, { ano: 2029, total: 6436, preliminar: true }], variacao_proximas: { de: 2025, ate: 2029, n: -859, pct: -11.8 } },
      creche: { anos: anos(14109, 13655, 13250), variacao: v(-859, -6.1), preliminar: true, proximas: [], proximas_motivo: "nascendo" },
    },
  },
};

describe("as crianças da idade no painel da escola (#809)", () => {
  it("a frase da pré: a escola, a rede, a geração e as que já nasceram", () => {
    expect(textoGeracaoEscola(ESCOLA, "pre_escola")).toBe(
      "Na pré-escola: a escola -25,6%; a rede municipal de Taubaté -5,7%; as crianças da idade em Taubaté -8,1%; as de 2029 já nasceram: -11,8% sobre 2025.");
  });

  it("a creche, com o preliminar e sem as próximas; fora da creche e da pré, nada", () => {
    expect(textoGeracaoEscola(ESCOLA, "creche")).toBe(
      "Na creche: a escola +25%; a rede municipal de Taubaté +2,2%; as crianças da idade em Taubaté -6,1% (com nascidos de dado preliminar).");
    expect(textoGeracaoEscola(ESCOLA, "anos_iniciais")).toBe("");
    expect(geracaoDaEscola(ESCOLA, "total")).toBeUndefined();
    expect(textoGeracaoEscola({ ...ESCOLA, rede: null }, "pre_escola")).toBe(
      "Na pré-escola: a escola -25,6%; as crianças da idade em Taubaté -8,1%; as de 2029 já nasceram: -11,8% sobre 2025.");
  });

  it("no painel: a coluna, as frases e o aviso", async () => {
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(ESCOLA), titulo: "As matrículas da escola" });
    expect(await screen.findByTestId("col-geracao")).toHaveTextContent("Crianças da idade em Taubaté");
    expect(screen.getByTestId("geracao-var-pre_escola")).toHaveTextContent("-8,1%");
    expect(screen.getByTestId("geracao-var-total")).toHaveTextContent("—");
    expect(screen.getByTestId("matriculas-geracao-pre_escola")).toHaveTextContent("as de 2029 já nasceram: -11,8% sobre 2025");
    expect(screen.getByTestId("matriculas-geracao-creche")).toHaveTextContent("Na creche: a escola +25%");
    expect(screen.getByTestId("matriculas-geracao-aviso")).toHaveTextContent("município inteiro (Taubaté)");
  });

  it("sem a geração (ou no painel da rede), nada muda", async () => {
    const { unmount } = render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue({ ...ESCOLA, geracao: null }), titulo: "X" });
    await screen.findByTestId("matriculas-resumo");
    expect(screen.queryByTestId("col-geracao")).toBeNull();
    expect(screen.queryByTestId("matriculas-geracao-aviso")).toBeNull();
    unmount();
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue({ ...ESCOLA, n_escolas: 2, ganharam: [], perderam: [] }), titulo: "X", rede: true });
    await screen.findByTestId("matriculas-resumo");
    expect(screen.queryByTestId("col-geracao")).toBeNull();
  });
});
