// src/features/contexto-ideb/mocks/handlers.js
import { http, HttpResponse } from "msw";
import { CONTEXTO_SJC, CONTEXTO_PEQUENA, TERRITORIO_SJC, ENTRE_SJC, DECOMPOSTO_SJC, FLUXO_REDES } from "./fixtures.js";

export const contextoIdebHandlers = [
  // #880/#881
  http.get("/api/redes/:codigo_ibge/ideb-decomposto", ({ params, request }) => {
    if (params.codigo_ibge === "9999999" || params.codigo_ibge === "1100015") return HttpResponse.json({ erro: "rede_sem_ideb" }, { status: 404 });
    const u = new URL(request.url).searchParams;
    return HttpResponse.json({ ...DECOMPOSTO_SJC, etapa: u.get("etapa") ?? "anos_iniciais", rede: u.get("rede") ?? "municipal" });
  }),
  // #882
  http.get("/api/ideb-decomposto/redes", ({ request }) => {
    const u = new URL(request.url).searchParams;
    const uf = u.get("uf");
    const redes = uf ? FLUXO_REDES.redes.filter((r) => r.uf === uf) : FLUXO_REDES.redes;
    return HttpResponse.json({ ...FLUXO_REDES, uf, etapa: u.get("etapa") ?? "anos_finais", redes, n_redes: redes.length });
  }),
  http.get("/api/redes/:codigo_ibge/contexto-ideb/entre-redes", ({ params, request }) => {
    const porte = new URL(request.url).searchParams.get("porte") ?? "todos";
    if (params.codigo_ibge === "1100015") return HttpResponse.json({ codigo_ibge: "1100015", uf: "RO", calculado: false, motivo: "A comparação entre as redes de RO ainda não foi calculada." });
    return HttpResponse.json({ ...ENTRE_SJC, codigo_ibge: params.codigo_ibge, filtro_porte: porte === "mesmo", n_redes: porte === "mesmo" ? 2 : 3 });
  }),
  http.get("/api/redes/:codigo_ibge/territorio", ({ params, request }) => {
    if (params.codigo_ibge === "9999999") return HttpResponse.json({ erro: "rede_sem_escolas" }, { status: 404 });
    const u = new URL(request.url).searchParams;
    const recorte = params.codigo_ibge === "3550308"
      ? { recorte: "setores_das_escolas", n_setores_municipio: 27301 } : {};
    // #827: o nível pedido (bairro: nenhuma área com cor)
    const nivel = u.get("nivel");
    const divisoes = nivel === "bairro"
      ? { ...TERRITORIO_SJC.divisoes, nivel: "bairro", areas: { type: "FeatureCollection", features: [] } } : TERRITORIO_SJC.divisoes;
    return HttpResponse.json({ ...TERRITORIO_SJC, ...recorte, divisoes, codigo_ibge: params.codigo_ibge,
      etapa: u.get("etapa") ?? "anos_iniciais", indicador: u.get("indicador") ?? "renda_media", rede: u.get("rede") ?? "municipal" });
  }),
  http.get("/api/redes/:codigo_ibge/contexto-ideb", ({ params, request }) => {
    const u = new URL(request.url).searchParams;
    const etapa = u.get("etapa") ?? "anos_iniciais";
    const rede = u.get("rede") ?? "municipal";
    if (params.codigo_ibge === "1100015") return HttpResponse.json(CONTEXTO_PEQUENA);
    if (params.codigo_ibge === "9999999") return HttpResponse.json({ erro: "rede_sem_ideb" }, { status: 404 });
    // #826: a rede estadual (com o médio), 16 escolas
    if (rede === "estadual") return HttpResponse.json({ ...CONTEXTO_SJC, codigo_ibge: params.codigo_ibge, etapa, rede, rotulo_rede: "rede estadual", n_escolas: 16 });
    return HttpResponse.json({ ...CONTEXTO_SJC, codigo_ibge: params.codigo_ibge, etapa });
  }),
];
