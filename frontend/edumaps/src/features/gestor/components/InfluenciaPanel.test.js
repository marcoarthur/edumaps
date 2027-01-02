import { describe, it, expect, beforeEach, vi } from "vitest";
import { render, screen, fireEvent, waitFor } from "@testing-library/svelte";
import { server } from "../../../mocks/server.js";
import { http, HttpResponse } from "msw";
import InfluenciaPanel from "./InfluenciaPanel.svelte";

vi.mock("@/features/map/components/LeafletMap.svelte", async () => {
  const { default: Stub } = await import("./__tests__/LeafletMapStub.svelte");
  return { default: Stub };
});

describe("InfluenciaPanel", () => {
  beforeEach(() => {
    // limpa a sessão para cada caso (o painel restaura do localStorage)
    localStorage.clear();
  });

  it("mostra a legenda dos três raios, áreas e proveniência", async () => {
    render(InfluenciaPanel, { inep: "11000040" });

    expect(
      await screen.findByRole("heading", { name: "Área de influência" }),
    ).toBeInTheDocument();

    // legenda com os três raios canônicos e suas áreas
    expect(await screen.findByText("500 m")).toBeInTheDocument();
    expect(screen.getByText("1 km", { selector: "span" })).toBeInTheDocument();
    expect(screen.getByText("2 km", { selector: "span" })).toBeInTheDocument();
    expect(screen.getByText(/0,7854 km²/)).toBeInTheDocument();

    // leitura do entorno socioeconômico (Censo 2022) por raio
    expect(screen.getByText(/5\.362 hab · 6\.867 hab\/km²/)).toBeInTheDocument();

    // proveniência da camada
    // #1179 (AI-03): a proveniência sem "tier", com o Censo Escolar e o do IBGE
    const prov = screen.getByTestId("influencia-proveniencia");
    expect(prov).toHaveTextContent(/Calculada em .*Censo Escolar 2025 e a população do Censo 2022 do IBGE\. Método influencia-v1\./);
    expect(prov).not.toHaveTextContent("tier");
    expect(screen.queryByText(/MapBiomas|INMET/)).toBeNull();

    // mapa presente (escola + feições)
    expect(screen.getByTestId("leaflet-map-stub")).toBeInTheDocument();
  });

  it("#1179: quem mora em volta, começando em 1 km, com o aviso do sigilo", async () => {
    render(InfluenciaPanel, { inep: "11000040" });
    const frase = await screen.findByTestId("influencia-frase");
    expect(frase).toHaveTextContent(
      "A até 1 km da escola, moram cerca de 20.039 pessoas; a renda média do responsável pelo domicílio é R$ 1.851 por mês; e 9% dos domicílios não têm água da rede (Censo 2022 do IBGE).",
    );
    const leituras = screen.getByTestId("influencia-leituras");
    expect(leituras).toHaveTextContent("Pessoas de 15 anos ou mais que não sabem ler e escrever 6%");
    expect(leituras).toHaveTextContent("Domicílios com esgoto inadequado (fossa rudimentar, vala, rio ou nenhum) 28%");
    // ausência não é zero
    expect(leituras).toHaveTextContent("Domicílios sem coleta de lixo —");
    expect(screen.getByTestId("influencia-sigilo")).toHaveTextContent("Parte do entorno (12% da área) está sem dado");

    await fireEvent.click(screen.getByTestId("influencia-raio-500"));
    expect(screen.getByTestId("influencia-frase")).toHaveTextContent("A até 500 m da escola, moram cerca de 5.362 pessoas");
    expect(screen.getByTestId("influencia-leituras")).toHaveTextContent("Domicílios sem banheiro de uso exclusivo menos de 1%");
    expect(screen.queryByTestId("influencia-sigilo")).toBeNull();
    expect(screen.getByTestId("influencia-raio-500")).toHaveAttribute("aria-pressed", "true");
  });

  it("#1179: sem leitura do entorno, diz que não há e não mostra zeros", async () => {
    server.use(
      http.get("/api/gestor/:codInep/influencia", async () => {
        const { INFLUENCIA_STATUS_FIXTURE: f } = await import("../mocks/influenciaFixtures.js");
        const semEntorno = structuredClone(f);
        semEntorno.geojson.features.forEach((x) => { x.properties.entorno = null; });
        return HttpResponse.json(semEntorno);
      }),
    );
    render(InfluenciaPanel, { inep: "11000040" });
    expect(await screen.findByTestId("influencia-frase")).toHaveTextContent("Não há leitura do Censo 2022 para este raio.");
    expect(screen.queryByTestId("influencia-leituras")).toBeNull();
  });

  it("liga e desliga um raio pela legenda", async () => {
    render(InfluenciaPanel, { inep: "11000040" });
    await screen.findByText("500 m");

    const cb = screen.getByRole("checkbox", { name: /1 km/ });
    expect(cb).toBeChecked();

    await fireEvent.click(cb);
    expect(cb).not.toBeChecked();

    await fireEvent.click(cb);
    expect(cb).toBeChecked();
  });

  it("mostra 'ainda não calculada' quando a camada não existe (404)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/influencia", () =>
        HttpResponse.json(
          { error: "Área de influência ainda não calculada para esta escola" },
          { status: 404 },
        ),
      ),
    );
    render(InfluenciaPanel, { inep: "11000040" });

    expect(
      await screen.findByText(/ainda não foi calculada/),
    ).toBeInTheDocument();
    // sem geometria não há mapa nem legenda
    expect(screen.queryByTestId("leaflet-map-stub")).not.toBeInTheDocument();
    expect(screen.queryByText("500 m")).not.toBeInTheDocument();
  });

  it("pede login quando não há sessão do gestor (401)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/influencia", () =>
        HttpResponse.json({ error: "Faça login como gestor." }, { status: 401 }),
      ),
    );
    render(InfluenciaPanel, { inep: "11000040" });

    expect(
      await screen.findByText(/Entre como gestor desta escola/),
    ).toBeInTheDocument();
  });

  it("nega acesso ao gestor de outra escola (403)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/influencia", () =>
        HttpResponse.json(
          { error: "Você só administra a sua própria escola." },
          { status: 403 },
        ),
      ),
    );
    render(InfluenciaPanel, { inep: "11000040" });

    await waitFor(() =>
      expect(
        screen.getByText(/Entre como gestor desta escola/),
      ).toBeInTheDocument(),
    );
  });

  it("mostra a mensagem do servidor em falha inesperada (500)", async () => {
    server.use(
      http.get("/api/gestor/:codInep/influencia", () =>
        HttpResponse.json(
          { error: "Falha ao consultar a camada de influência." },
          { status: 500 },
        ),
      ),
    );
    render(InfluenciaPanel, { inep: "11000040" });

    expect(
      await screen.findByText(/Falha ao consultar a camada de influência/),
    ).toBeInTheDocument();
  });
});
