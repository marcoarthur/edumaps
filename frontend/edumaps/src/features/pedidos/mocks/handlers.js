// src/features/pedidos/mocks/handlers.js
// #1031: o MSW padrão dos pedidos da rede (sem pedidos). Os testes trocam
// pelo que precisam com server.use.
import { http, HttpResponse } from "msw";

export const pedidosHandlers = [
  http.get("/api/gestor/:cod_inep/pedidos", () =>
    HttpResponse.json({ confirmada: 1, hoje: "2026-12-21", resumo: { pendentes: 0, atrasados: 0, vencem_7_dias: 0, proximo: null }, pedidos: [] })),
  http.get("/api/rede/pedidos", () =>
    HttpResponse.json({ hoje: "2026-12-21", resumo: { abertos: 0, escolas_sem_resposta: 0, atrasadas: 0 }, pedidos: [] })),
  http.get("/api/rede/pedidos/conselho", () =>
    HttpResponse.json({ ano: 2026, pedidos: 0, escolas_pedidas: 0, respondido: 0, respondido_com_atraso: 0, atrasado: 0, pendente: 0 })),
];
