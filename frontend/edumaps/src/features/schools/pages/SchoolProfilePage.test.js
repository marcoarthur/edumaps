// src/features/schools/pages/SchoolProfilePage.test.js
import { describe, it, expect, afterEach } from "vitest";
import { render, screen } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import SchoolProfilePage from "./SchoolProfilePage.svelte";

function renderWithQuery(query) {
  window.history.replaceState({}, "", `/escola/perfil${query}`);
  return render(SchoolProfilePage);
}

describe("SchoolProfilePage", () => {
  afterEach(() => window.history.replaceState({}, "", "/"));

  it("carrega e renderiza o perfil via MSW", async () => {
    renderWithQuery("?inep=35123456");

    await screen.findByText("EMEF Exemplo");
    expect(screen.getByText("Posição relativa")).toBeInTheDocument();
    expect(screen.getByText("Sinais de atenção")).toBeInTheDocument();
    // a evolução vem de outra chamada (mesmo inep), em paralelo
    expect(await screen.findByText("Evolução")).toBeInTheDocument();
    expect(screen.getByText("Anos Finais")).toBeInTheDocument();
  });

  it("exibe erro quando a escola não é encontrada (400)", async () => {
    server.use(
      http.get("/api/school/:codInep/profile", () =>
        HttpResponse.json({ error: "Escola não encontrada." }, { status: 400 }),
      ),
    );
    renderWithQuery("?inep=99999999");

    await screen.findByText("Escola não encontrada.");
  });

  it("a escola paralisada mostra a situação, sem as comparações (#1081)", async () => {
    server.use(
      http.get("/api/school/:codInep/profile", () =>
        HttpResponse.json({
          analysis: "school_profile",
          fora_de_funcionamento: {
            codigo_inep: "60108101", escola: "Escola Paralisada", municipio: "Teste", uf: "ZZ",
            ano_censo: 2025, situacao: "paralisada", rotulo: "paralisada", em_funcionamento: false,
            ultimo_censo_em_atividade: 2021,
            ultimo_ideb: { ano: 2021, etapa: "fundamental_ii", rotulo_etapa: "anos finais", valor: 4.5 },
            frase: "",
          },
        }),
      ),
    );
    renderWithQuery("?inep=60108101");

    const frase = await screen.findByTestId("situacao-frase");
    expect(frase).toHaveTextContent("Esta escola está paralisada no Censo Escolar de 2025.");
    expect(screen.getByTestId("situacao-ultimo-censo")).toHaveTextContent("2021");
    expect(screen.getByTestId("situacao-ultimo-ideb")).toHaveTextContent("4,5 em 2021 (anos finais)");
    expect(screen.getByRole("link", { name: /painel da escola/i })).toHaveAttribute("href", "/escola/panel?inep=60108101");
    expect(screen.queryByText("Posição relativa")).not.toBeInTheDocument();
  });

  it("o INEP fora do Censo (404) diz isso", async () => {
    server.use(
      http.get("/api/school/:codInep/profile", () =>
        HttpResponse.json({ erro: "escola_nao_encontrada", error: "Escola não encontrada no Censo Escolar: INEP 99999999" }, { status: 404 }),
      ),
    );
    renderWithQuery("?inep=99999999");
    await screen.findByText("Escola não encontrada no Censo Escolar: INEP 99999999");
  });

  it("exibe erro quando nenhum INEP é informado", async () => {
    renderWithQuery("");

    await screen.findByText(/Nenhum código INEP informado/);
  });
});
