// src/features/contexto-ideb/api/idebDecompostoApi.js
// #880/#881: espelha GET /api/redes/:codigo_ibge/ideb-decomposto.
// #882: espelha GET /api/ideb-decomposto/redes (público).
import { apiClient } from "@/shared/api/client.js";

export function getIdebDecompostoRede(codigoIbge, etapa = "anos_iniciais", rede = "municipal") {
  return apiClient.get(`/api/redes/${codigoIbge}/ideb-decomposto`, { etapa, rede });
}

export function getFluxoEntreRedes(etapa = "anos_finais", uf = "") {
  return apiClient.get("/api/ideb-decomposto/redes", uf ? { etapa, uf } : { etapa });
}
