// src/features/contexto-ideb/api/contextoIdebApi.js
// #692 (épico #689): espelha GET /api/redes/:codigo_ibge/contexto-ideb
// (Controller::SchoolNetwork#contexto_ideb, #691).
import { apiClient } from "@/shared/api/client.js";

/**
 * O que pesa no IDEB da rede na etapa. #826: a rede estadual (com o médio).
 * @param {string|number} codigoIbge
 * @param {string} [etapa]
 * @param {string} [rede] municipal (sem pedir) ou estadual
 */
export function getContextoIdeb(codigoIbge, etapa = "anos_iniciais", rede = "municipal") {
  return apiClient.get(`/api/redes/${codigoIbge}/contexto-ideb`, rede === "estadual" ? { etapa, rede } : { etapa });
}
