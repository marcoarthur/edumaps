// src/features/gestor/components/planos/DiretrizesPainel.test.js — #840.
import { describe, it, expect, vi, beforeEach } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import DiretrizesPainel from "./DiretrizesPainel.svelte";
import * as api from "../../api/gestorDiretrizesApi.js";
import { exercicioDaAcao, resumoDiretriz } from "../../constants/diretrizes.js";

vi.mock("../../api/gestorDiretrizesApi.js", () => ({
  getDestinacoes: vi.fn(),
  criarConsulta: vi.fn(),
  getConsulta: vi.fn(),
  decidirConsulta: vi.fn(),
}));

const DEST = {
  exercicio: 2025, ano_pdde: 2025,
  destinacoes: [
    { destinacao: "PDDE Qualidade - Escola e Comunidade", propria: false, normas: [{ id: "g", nome: "Resolução CD/FNDE nº 15/2021", url_oficial: "https://www.gov.br/a.pdf" }] },
    { destinacao: "PDDE Basico - 1 Parcela", propria: true, normas: [{ id: "g", nome: "Resolução CD/FNDE nº 15/2021", url_oficial: "https://www.gov.br/a.pdf" }] },
  ],
};
const CIT_VEDA = { norma: "Resolução CD/FNDE nº 15/2021", norma_id: "g", dispositivo: "Art. 4º, § 2º, II", texto: "É vedada … gastos com pessoal", vedacao: 1, url_oficial: "https://www.gov.br/a.pdf" };
const pronta = (estado, extra = {}) => ({
  id: 7, situacao: "pronta", estado, acao: "Pagar o vigia", destinacao: "PDDE Basico - 1 Parcela", exercicio: 2025,
  versao: "diretrizes-v2", citados: estado === "nao_encontrei" ? [] : [CIT_VEDA], justificativa: "", ...extra,
});

const abrir = (props = {}) => {
  const onDecisao = vi.fn();
  render(DiretrizesPainel, { inep: "60840001", acao: "Pagar o vigia", exercicio: 2025, onDecisao, intervalo: 1, ...props });
  return onDecisao;
};

describe("DiretrizesPainel", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    api.getDestinacoes.mockResolvedValue(DEST);
    api.criarConsulta.mockResolvedValue({ id: 7, situacao: "pendente" });
  });

  it("lista só as destinações da escola e escolhe o PDDE Básico", async () => {
    abrir();
    const sel = await screen.findByRole("combobox", { name: /Destinação/ });
    expect(sel.value).toBe("PDDE Basico - 1 Parcela");
    expect(api.getDestinacoes).toHaveBeenCalledWith("60840001", 2025);
    expect(screen.getByRole("link", { name: "Resolução CD/FNDE nº 15/2021" })).toHaveAttribute("href", "https://www.gov.br/a.pdf");
  });

  it("sem repasse no exercício: diz que não há norma a consultar", async () => {
    api.getDestinacoes.mockResolvedValue({ exercicio: 2025, ano_pdde: 2025, destinacoes: [] });
    abrir();
    expect(await screen.findByTestId("sem-destinacao")).toHaveTextContent("não recebeu repasse do PDDE em 2025");
    expect(screen.queryByRole("button", { name: /Consultar/ })).not.toBeInTheDocument();
  });

  it("vedação: acompanha o job, cita o trecho e exige o motivo para seguir", async () => {
    api.getConsulta.mockResolvedValueOnce({ id: 7, situacao: "pendente" }).mockResolvedValue(pronta("ha_vedacao"));
    const onDecisao = abrir();
    await fireEvent.click(await screen.findByRole("button", { name: "Consultar as normas" }));
    expect(await screen.findByText("A norma veda")).toBeInTheDocument();
    expect(api.getConsulta).toHaveBeenCalledTimes(2);
    expect(screen.getByText(/Art\. 4º, § 2º, II/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Ler na norma oficial" })).toBeInTheDocument();
    expect(screen.queryByText(/score|similaridade/i)).not.toBeInTheDocument();
    // #842: pronta e sem escolha, a consulta sobe mesmo assim, para ser ligada à ação
    await waitFor(() => expect(onDecisao).toHaveBeenLastCalledWith({ consulta_id: 7, decisao: null, motivo: null, reuniao_id: null }));
    await fireEvent.click(screen.getByLabelText("Seguir apesar da vedação"));
    await fireEvent.input(screen.getByLabelText(/Por quê/), { target: { value: "O conselho aprovou" } });
    await waitFor(() => expect(onDecisao).toHaveBeenLastCalledWith({ consulta_id: 7, decisao: "seguir_apesar", motivo: "O conselho aprovou", reuniao_id: null }));
  });

  it("há base: confirmar a ação", async () => {
    api.getConsulta.mockResolvedValue(pronta("ha_base", { citados: [{ ...CIT_VEDA, vedacao: 0, dispositivo: "Art. 4º, III" }] }));
    const onDecisao = abrir();
    await fireEvent.click(await screen.findByRole("button", { name: "Consultar as normas" }));
    expect(await screen.findByText("Há base nas normas")).toBeInTheDocument();
    expect(screen.queryByLabelText("Seguir apesar da vedação")).not.toBeInTheDocument();
    await fireEvent.click(screen.getByLabelText(/confirmo a ação/));
    await waitFor(() => expect(onDecisao).toHaveBeenLastCalledWith(expect.objectContaining({ consulta_id: 7, decisao: "confirmada" })));
  });

  it("não encontrei: diz que não é proibição", async () => {
    api.getConsulta.mockResolvedValue(pronta("nao_encontrei"));
    abrir();
    await fireEvent.click(await screen.findByRole("button", { name: "Consultar as normas" }));
    expect(await screen.findByText("Não encontrei base clara")).toBeInTheDocument();
    expect(screen.getByText(/Não é uma proibição/)).toBeInTheDocument();
  });

  it("o erro do serviço aparece, sem travar o formulário", async () => {
    api.getConsulta.mockResolvedValue({ id: 7, situacao: "erro", erro: "x" });
    abrir();
    await fireEvent.click(await screen.findByRole("button", { name: "Consultar as normas" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("não respondeu");
    expect(screen.getByRole("button", { name: "Consultar de novo" })).toBeEnabled();
  });
});

describe("constantes das diretrizes", () => {
  it("o exercício: prazo, senão início, senão o ano corrente", () => {
    expect(exercicioDaAcao({ prazo: "2026-03-01", inicio: "2025-01-01" })).toBe(2026);
    expect(exercicioDaAcao({ inicio: "2025-01-01" })).toBe(2025);
    expect(exercicioDaAcao({}, new Date("2027-05-05"))).toBe(2027);
  });
  it("o resumo na linha da ação", () => {
    expect(resumoDiretriz({ estado: "ha_vedacao", decisao: "seguir_apesar" })).toBe("Normas: A norma veda · segue apesar da vedação");
    expect(resumoDiretriz({ estado: "ha_vedacao", decisao: null })).toBe("Normas: A norma veda · sem decisão");
    expect(resumoDiretriz({ estado: "nao_encontrei", decisao: null })).toBe("Normas: Não encontrei base clara");
    expect(resumoDiretriz(null)).toBeNull();
  });
});
