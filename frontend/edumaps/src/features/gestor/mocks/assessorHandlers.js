// src/features/gestor/mocks/assessorHandlers.js — #856: o assessor sem apontes.
import { http, HttpResponse } from "msw";

export const gestorAssessorHandlers = [
  http.get("/api/gestor/:inep/assessor", () => HttpResponse.json({ versao: "assessor-v1", perfil: null, apontes: [] })),
];
