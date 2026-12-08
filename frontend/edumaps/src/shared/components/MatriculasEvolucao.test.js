// #780 (DS-03): a evolução das matrículas da escola e da rede.
import { describe, it, expect, vi } from "vitest";
import { render, screen, within } from "@testing-library/svelte";
import MatriculasEvolucao from "./MatriculasEvolucao.svelte";
import userEvent from "@testing-library/user-event";
import { OUTRAS } from "../utils/matriculasRedes.fixture.js";
import { VIZINHAS } from "../utils/matriculasVizinhas.fixture.js";

const anos = (a, b, c) => [{ ano: 2023, total: a }, { ano: 2024, total: b }, { ano: 2025, total: c }];
const ESCOLA = {
  edicoes: [2023, 2024, 2025], fonte: "Censo Escolar (INEP)", base_min: 30, etapas: [
    { etapa: "total", rotulo: "Educação básica (total)", anos: anos(237, 234, 229), variacao: { de: 2023, ate: 2025, n: -8, pct: -3.4 } },
    { etapa: "creche", rotulo: "Creche", anos: anos(104, 105, 130), variacao: { de: 2023, ate: 2025, n: 26, pct: 25 } },
    { etapa: "especial", rotulo: "Educação especial", anos: anos(5, 9, 7), variacao: { de: 2023, ate: 2025, n: 2, pct: null, base_pequena: true } },
    { etapa: "medio", rotulo: "Ensino médio", anos: anos(null, 20, 25), variacao: null, variacao_motivo: "sem_edicao_anterior" },
  ] };

describe("MatriculasEvolucao (#780)", () => {
  it("a escola: o resumo, a série por etapa e as regras da variação", async () => {
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(ESCOLA), titulo: "As matrículas da escola" });
    expect(await screen.findByTestId("matriculas-resumo")).toHaveTextContent("Perdeu 8 aluno(s) de 2023 a 2025 (-3,4%).");
    expect(screen.getByRole("heading", { name: "As matrículas da escola, 2023 a 2025" })).toBeInTheDocument();
    expect(screen.getByTestId("etapa-creche")).toHaveTextContent("104105130▲ +26 (+25%)");
    expect(screen.getByTestId("etapa-especial")).toHaveTextContent(/▲ \+2$/);
    expect(screen.getByTestId("etapa-medio")).toHaveTextContent("—2025sem a edição anterior");
  });

  it("a rede: as escolas que mais ganharam e perderam, com link", async () => {
    const R = { ...ESCOLA, n_escolas: 127,
      ganharam: [{ cod_inep: 35000001, nome: "EMEF A", de: 100, ate: 150, variacao: { n: 50, pct: 50 } }],
      perderam: [{ cod_inep: 35000002, nome: "EMEF B", de: 300, ate: 240, variacao: { n: -60, pct: -20 } }] };
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(R), titulo: "As matrículas da rede", rede: true });
    expect(await screen.findByTestId("matriculas-resumo")).toHaveTextContent("somando as 127 escolas da rede");
    const per = screen.getByTestId("destaque-perderam");
    expect(within(per).getByText("EMEF B")).toHaveAttribute("href", "/escola/panel?inep=35000002");
    expect(per).toHaveTextContent("300 → 240 (▼ −60 (-20%))");
  });

  it("sem série e com erro: diz isso, sem derrubar a página", async () => {
    const { unmount } = render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue({ edicoes: [], etapas: [] }), titulo: "X" });
    expect(await screen.findByText("Sem a série das matrículas do Censo Escolar.")).toBeInTheDocument();
    unmount();
    render(MatriculasEvolucao, { carregar: vi.fn().mockRejectedValue(new Error("x")), titulo: "X" });
    expect(await screen.findByRole("alert")).toHaveTextContent("Não foi possível carregar a evolução das matrículas.");
  });

  it("#789: a escola com a variação da sua rede ao lado, por etapa", async () => {
    const E = { ...ESCOLA, rede: { rede: "municipal", rotulo: "rede municipal de Taubaté", etapas: [
      { etapa: "total", variacao: { n: -1826, pct: -4.4 } }, { etapa: "creche", variacao: { n: 30, pct: 2.2 } } ] } };
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(E), titulo: "As matrículas da escola" });
    expect(await screen.findByTestId("matriculas-resumo-rede")).toHaveTextContent("Rede municipal de Taubaté no mesmo período: -4,4%.");
    expect(screen.getByTestId("matriculas-resumo")).toHaveTextContent("(-3,4%). Rede municipal");
    expect(screen.getByTestId("col-rede")).toHaveTextContent("Rede municipal de Taubaté");
    expect(screen.getByTestId("rede-var-creche")).toHaveTextContent("+2,2%");
    expect(screen.getByTestId("rede-var-medio")).toHaveTextContent("—");
  });

  it("#789: a rede com as outras redes do município, a etapa e o aviso", async () => {
    const R = { ...ESCOLA, n_escolas: 127, ganharam: [], perderam: [], outras_redes: OUTRAS };
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(R), titulo: "As matrículas da rede", rede: true });
    expect(await screen.findByTestId("outras-redes-resumo")).toHaveTextContent("rede municipal -4,4%, rede estadual -14,6%, escolas privadas +0,5%; o município -5%.");
    expect(screen.getByTestId("outra-rede-municipal")).toHaveTextContent("Rede municipal (a sua rede)");
    expect(screen.getByTestId("outras-redes-aviso")).toHaveTextContent("não segue o aluno");
    await userEvent.selectOptions(screen.getByTestId("outras-redes-etapa"), "anos_iniciais");
    expect(screen.getByTestId("outra-rede-privada")).toHaveTextContent("não oferece esta etapa");
    expect(screen.getByTestId("outra-rede-estadual")).toHaveTextContent("sem a edição anterior");
  });

  it("#789: sem a rede carregada em todas as edições, diz isso", async () => {
    const R = { ...ESCOLA, n_escolas: 1, ganharam: [], perderam: [], outras_redes: { disponivel: false, motivo: "serie_sem_rede", redes: [] } };
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(R), titulo: "X", rede: true });
    expect(await screen.findByTestId("outras-redes-indisponivel")).toHaveTextContent("ainda não está carregada");
  });

  it("#798: a escola com as públicas vizinhas; a rede, sem", async () => {
    const vizinhas = vi.fn().mockResolvedValue(VIZINHAS);
    const { unmount } = render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue(ESCOLA), titulo: "X", vizinhas });
    expect(await screen.findByTestId("vizinhas-resumo")).toHaveTextContent("Na pré-escola");
    expect(vizinhas).toHaveBeenCalledWith(1000);
    unmount();
    render(MatriculasEvolucao, { carregar: vi.fn().mockResolvedValue({ ...ESCOLA, n_escolas: 2, ganharam: [], perderam: [] }), titulo: "X", rede: true, vizinhas });
    await screen.findByTestId("matriculas-resumo");
    expect(screen.queryByTestId("matriculas-vizinhas")).toBeNull();
  });
});
