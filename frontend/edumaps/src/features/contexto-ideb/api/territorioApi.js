// src/features/contexto-ideb/api/territorioApi.js
// #693 (épico #689): espelha GET /api/redes/:codigo_ibge/territorio.
import { apiClient } from "@/shared/api/client.js";

// #826: a rede estadual (rede = "estadual").
export function getTerritorioRede(codigoIbge, etapa = "anos_iniciais", indicador = "renda_media", rede = "municipal") {
  return apiClient.get(`/api/redes/${codigoIbge}/territorio`, rede === "estadual" ? { etapa, indicador, rede } : { etapa, indicador });
}
