// src/features/schools/mocks/handlers.js
import { http, HttpResponse } from "msw";
import {
  DEMO_SCHOOL_COD_INEP,
  INDICATORS_FIXTURE,
  RANKING_FIXTURES,
  PROFILE_FIXTURE,
  EVOLUTION_FIXTURE,
  IVET_FIXTURE,
  ISOCRONA_FIXTURE,
} from "./fixtures.js";

export const schoolsHandlers = [
  // #1122 (EQ-02): a equipe da escola na folha; por padrão, sem folha
  http.get("/api/school/:codInep/equipe", () => HttpResponse.json({ tem_folha: false })),
  // #614: os anos com folha da rede municipal (o link do perfil da rede)
  http.get("/api/city/:codigoIbge/finance/anos", ({ params }) =>
    HttpResponse.json({ codigo_ibge: params.codigoIbge, anos: params.codigoIbge === "5103403" ? [2025, 2026] : [] })),
  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/profile`, () => {
    return HttpResponse.json(PROFILE_FIXTURE);
  }),

  http.get("/api/school/:codInep/profile", () => {
    return HttpResponse.json(
      { error: "Escola não encontrada." },
      { status: 400 },
    );
  }),

  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/evolution`, () => {
    return HttpResponse.json(EVOLUTION_FIXTURE);
  }),

  http.get("/api/school/:codInep/evolution", () => {
    return HttpResponse.json(
      { error: "Escola não encontrada." },
      { status: 400 },
    );
  }),
  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/indicators`, () => {
    return HttpResponse.json(INDICATORS_FIXTURE);
  }),

  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/ranking`, ({ request }) => {
    const url = new URL(request.url);
    const indicador = url.searchParams.get("indicador");
    const rede = url.searchParams.get("rede");

    const meta = INDICATORS_FIXTURE.find((i) => i.id === indicador);
    if (meta && !meta.available) {
      return HttpResponse.json(
        {
          error: `Indicador "${meta.label}" não está disponível para esta escola.`,
        },
        { status: 404 },
      );
    }

    const data = RANKING_FIXTURES[indicador];
    if (!data) {
      return HttpResponse.json(
        { error: "Indicador não encontrado." },
        { status: 404 },
      );
    }

    // Simula filtro por rede (apenas para teste)
    const responseData = { ...data };
    if (rede) {
      responseData.rede = rede;
      // Ajustar posições/totais para simular filtro
      responseData.ranking.municipio = { posicao: 1, total: 10, percentil: 90 };
      responseData.ranking.estado = { posicao: 3, total: 50, percentil: 94 };
    }

    return HttpResponse.json(responseData);
  }),

  // Qualquer outra escola (fora da fixture) retorna 404
  http.get("/api/school/:codInep/ranking", () => {
    return HttpResponse.json(
      { error: "Escola não encontrada." },
      { status: 404 },
    );
  }),

  http.get("/api/school/:codInep/indicators", () => {
    return HttpResponse.json([]);
  }),

  // IVET e isócrona (#296): demo tem medição publicável; demais INEPs 404
  // (escola fora da cobertura / sem medição) — o painel tolera a ausência.
  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/ivet`, () => {
    return HttpResponse.json(IVET_FIXTURE);
  }),

  http.get("/api/school/:codInep/ivet", () => {
    return HttpResponse.json({ error: "Escola sem medição de IVET" }, { status: 404 });
  }),

  http.get(`/api/school/${DEMO_SCHOOL_COD_INEP}/isocrona`, () => {
    return HttpResponse.json(ISOCRONA_FIXTURE);
  }),

  http.get("/api/school/:codInep/isocrona", () => {
    return HttpResponse.json({ error: "Escola sem extração de isócrona" }, { status: 404 });
  }),
];
