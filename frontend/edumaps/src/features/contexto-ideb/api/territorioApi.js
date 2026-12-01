// src/features/contexto-ideb/api/territorioApi.js
// #693 (épico #689): espelha GET /api/redes/:codigo_ibge/territorio.
import { apiClient } from "@/shared/api/client.js";

export function getTerritorioRede(codigoIbge, etapa = "anos_iniciais", indicador = "renda_media") {
  return apiClient.get(`/api/redes/${codigoIbge}/territorio`, { etapa, indicador });
}
