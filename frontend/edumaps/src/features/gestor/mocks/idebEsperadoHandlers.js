// src/features/gestor/mocks/idebEsperadoHandlers.js — #891: a escola sem IDEB (sem cartão).
import { http, HttpResponse } from "msw";

export const gestorIdebEsperadoHandlers = [
  http.get("/api/gestor/:inep/ideb-esperado", () => HttpResponse.json({ versao: "ideb-esperado-v2", aviso: "", faixas: {}, casos: {}, etapas: [] })),
];
