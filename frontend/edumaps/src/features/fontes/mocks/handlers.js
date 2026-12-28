// src/features/fontes/mocks/handlers.js
import { http, HttpResponse } from "msw";
import { FONTES_FIXTURE } from "./fixtures.js";

export const fontesHandlers = [
  http.get("*/api/fontes", () => HttpResponse.json(FONTES_FIXTURE)),
  http.get("*/api/fontes/motor", () =>
    HttpResponse.json({
      edubr: {
        versao: "0.1.0",
        commit: "ea9b2c14f498199a9d222fa9f2079b54d3d160b2",
        tag_fixada: "v0.1.0",
        commit_fixado: "ea9b2c14f498199a9d222fa9f2079b54d3d160b2",
        confere: true,
      },
      edumaps_analytics: "0.4.0",
    }),
  ),
];
