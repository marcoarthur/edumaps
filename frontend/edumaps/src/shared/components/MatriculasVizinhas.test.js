// #798 (DU-02): as escolas públicas vizinhas no painel da escola.
import { describe, it, expect, vi } from "vitest";
import { render, screen, waitFor } from "@testing-library/svelte";
import userEvent from "@testing-library/user-event";
import MatriculasVizinhas from "./MatriculasVizinhas.svelte";
import { VIZINHAS } from "../utils/matriculasVizinhas.fixture.js";

describe("MatriculasVizinhas (#798)", () => {
  it("abre na etapa que a escola mais perdeu, com a lista e o aviso", async () => {
    render(MatriculasVizinhas, { carregar: vi.fn().mockResolvedValue(VIZINHAS) });
    expect(await screen.findByTestId("vizinhas-resumo")).toHaveTextContent("Na pré-escola, de 2023 a 2025, a escola perdeu 34 aluno(s)");
    expect(screen.getByTestId("vizinhas-etapa")).toHaveValue("pre_escola");
    expect(screen.getByTestId("vizinha-35000004")).toHaveTextContent("EMEI Fechoumunicipal284 m40—fechou (−40)");
    expect(screen.getByText("EMEI Dolores")).toHaveAttribute("href", "/escola/panel?inep=35057447");
    expect(screen.queryByTestId("vizinha-35000006")).toBeNull();
    expect(screen.getByTestId("vizinhas-aviso")).toHaveTextContent("não segue o aluno");
  });

  it("a etapa e o raio mudam a lista; o raio recarrega", async () => {
    const carregar = vi.fn().mockResolvedValue(VIZINHAS);
    render(MatriculasVizinhas, { carregar });
    await screen.findByTestId("vizinhas-resumo");
    expect(carregar).toHaveBeenCalledWith(1000);
    await userEvent.selectOptions(screen.getByTestId("vizinhas-etapa"), "medio");
    expect(screen.getByTestId("vizinha-35000006")).toHaveTextContent("estadual");
    expect(screen.getByTestId("vizinhas-etapa")).toHaveValue("medio");
    await userEvent.selectOptions(screen.getByTestId("vizinhas-raio"), "2000");
    await waitFor(() => expect(carregar).toHaveBeenCalledWith(2000));
    expect(screen.getByTestId("vizinhas-etapa")).toHaveValue("medio");
  });

  it("sem a localização e com erro", async () => {
    const { unmount } = render(MatriculasVizinhas, { carregar: vi.fn().mockResolvedValue({ disponivel: false, motivo: "sem_localizacao" }) });
    expect(await screen.findByTestId("vizinhas-indisponivel")).toHaveTextContent("não tem a localização");
    unmount();
    render(MatriculasVizinhas, { carregar: vi.fn().mockRejectedValue(new Error("x")) });
    expect(await screen.findByRole("alert")).toHaveTextContent("Não foi possível carregar as escolas vizinhas.");
  });
});
