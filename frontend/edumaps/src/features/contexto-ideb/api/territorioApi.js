// src/features/contexto-ideb/api/territorioApi.js
// #693 (épico #689): espelha GET /api/redes/:codigo_ibge/territorio.
import { apiClient } from "@/shared/api/client.js";

// #826: a rede estadual (rede = "estadual"). #827: o nível das divisões (sem ele, o padrão).
export function getTerritorioRede(codigoIbge, etapa = "anos_iniciais", indicador = "renda_media", rede = "municipal", nivel = null) {
  const p = { etapa, indicador };
  if (rede === "estadual") p.rede = rede;
  if (nivel) p.nivel = nivel;
  return apiClient.get(`/api/redes/${codigoIbge}/territorio`, p);
}
