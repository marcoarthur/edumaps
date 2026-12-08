// #790 (DT-03): o bloco das matrículas das redes municipais da UF.
import { describe, it, expect, vi } from "vitest";
import { render, screen } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import MatriculasRedes from "./MatriculasRedes.svelte";
import { MAT, MAT_ETAPAS } from "../utils/matriculasRedes.fixture.js";

vi.mock("@/features/ranking-recorte/utils/formato.js", async (orig) => ({ ...(await orig()), baixarCsv: vi.fn() }));

describe("MatriculasRedes (#790)", () => {
  it("a frase, a tabela (só as de mil alunos, por padrão) e o repasse ao lado", async () => {
    render(MatriculasRedes, { matriculas: MAT, uf: "SP" });
    expect(screen.getByTestId("matriculas-redes-resumo")).toHaveTextContent("2 de 4 redes municipais perderam alunos");
    expect(screen.getByRole("heading", { name: "As matrículas das redes, 2023 a 2025" })).toBeInTheDocument();
    expect(screen.getByTestId("matriculas-redes-n")).toHaveTextContent("3 redes na lista.");
    expect(screen.getByTestId("mat-rede-3520608")).toHaveTextContent("Ilha Solteira");
    expect(screen.getByTestId("mat-rede-3520608")).toHaveTextContent("2.2601.932-14,5%R$ 419R$ 9.000");
    expect(screen.queryByTestId("mat-rede-3500105")).toBeNull();
    expect(screen.getByTestId("mat-rede-3500204")).toHaveTextContent("sem a edição anterior");
  });

  it("o filtro e o mínimo de alunos", async () => {
    render(MatriculasRedes, { matriculas: MAT, uf: "SP" });
    await userEvent.selectOptions(screen.getByTestId("filtro-matriculas"), "perdeu10");
    expect(screen.getByTestId("matriculas-redes-n")).toHaveTextContent("1 rede na lista.");
    await userEvent.selectOptions(screen.getByTestId("filtro-matriculas"), "ganhou");
    expect(screen.getByTestId("matriculas-redes-vazia")).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("filtro-min-alunos"));
    expect(screen.getByTestId("mat-rede-3500105")).toHaveTextContent("+5 aluno(s)");
  });

  it("sem a rede carregada em todas as edições, diz isso", () => {
    render(MatriculasRedes, { matriculas: { disponivel: false, motivo: "serie_sem_rede", edicoes: [], redes: [] }, uf: "SP" });
    expect(screen.getByTestId("matriculas-redes-indisponivel")).toHaveTextContent("ainda não está carregada");
  });
  it("#799: a frase por etapa e o seletor, com o mínimo pela rede inteira", async () => {
    render(MatriculasRedes, { matriculas: MAT_ETAPAS, uf: "SP" });
    expect(screen.getByTestId("matriculas-etapas-uf")).toHaveTextContent("A soma das redes caiu 2,4% de 2023 a 2025, mas os anos iniciais cresceram 1,4%");
    await userEvent.click(screen.getByTestId("etapa-matriculas-pre_escola"));
    expect(screen.getByTestId("matriculas-redes-resumo")).toHaveTextContent("430 de 4 redes municipais perderam alunos na pré-escola");
    expect(screen.getByTestId("mat-rede-3520608")).toHaveTextContent("500400-20%");
    expect(screen.getByTestId("matriculas-redes-n")).toHaveTextContent("3 redes na lista.");
    expect(screen.getByRole("button", { name: /Pré-escola: Matrículas 2023/ })).toBeInTheDocument();
    await userEvent.click(screen.getByTestId("etapa-matriculas-medio"));
    expect(screen.getByTestId("mat-rede-3520608")).toHaveTextContent("00—");
    await userEvent.click(screen.getByTestId("etapa-matriculas-creche"));
    await userEvent.click(screen.getByTestId("filtro-min-alunos"));
    expect(screen.getByTestId("mat-rede-3500105")).toHaveTextContent("abriu a etapa");
  });
});
