// src/features/contexto-ideb/api/contextoIdebApi.js
// #692 (épico #689): espelha GET /api/redes/:codigo_ibge/contexto-ideb
// (Controller::SchoolNetwork#contexto_ideb, #691).
import { apiClient } from "@/shared/api/client.js";

/**
 * O que pesa no IDEB da rede municipal na etapa.
 * @param {string|number} codigoIbge
 * @param {string} [etapa]
 */
export function getContextoIdeb(codigoIbge, etapa = "anos_iniciais") {
  return apiClient.get(`/api/redes/${codigoIbge}/contexto-ideb`, { etapa });
}
