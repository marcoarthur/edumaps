// src/features/contexto-ideb/mocks/handlers.js
import { http, HttpResponse } from "msw";
import { CONTEXTO_SJC, CONTEXTO_PEQUENA, TERRITORIO_SJC } from "./fixtures.js";

export const contextoIdebHandlers = [
  http.get("/api/redes/:codigo_ibge/territorio", ({ params, request }) => {
    if (params.codigo_ibge === "9999999") return HttpResponse.json({ erro: "rede_sem_escolas" }, { status: 404 });
    const u = new URL(request.url).searchParams;
    const recorte = params.codigo_ibge === "3550308"
      ? { recorte: "setores_das_escolas", n_setores_municipio: 27301 } : {};
    return HttpResponse.json({ ...TERRITORIO_SJC, ...recorte, codigo_ibge: params.codigo_ibge,
      etapa: u.get("etapa") ?? "anos_iniciais", indicador: u.get("indicador") ?? "renda_media" });
  }),
  http.get("/api/redes/:codigo_ibge/contexto-ideb", ({ params, request }) => {
    const etapa = new URL(request.url).searchParams.get("etapa") ?? "anos_iniciais";
    if (params.codigo_ibge === "1100015") return HttpResponse.json(CONTEXTO_PEQUENA);
    if (params.codigo_ibge === "9999999") return HttpResponse.json({ erro: "rede_sem_ideb" }, { status: 404 });
    return HttpResponse.json({ ...CONTEXTO_SJC, codigo_ibge: params.codigo_ibge, etapa });
  }),
];
