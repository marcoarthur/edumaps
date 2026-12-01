// src/features/contexto-ideb/api/entreRedesApi.js
// #695 (épico #689): espelha GET /api/redes/:codigo_ibge/contexto-ideb/entre-redes.
import { apiClient } from "@/shared/api/client.js";

export function getEntreRedes(codigoIbge, etapa = "anos_iniciais", porte = "todos") {
  return apiClient.get(`/api/redes/${codigoIbge}/contexto-ideb/entre-redes`, { etapa, porte });
}
