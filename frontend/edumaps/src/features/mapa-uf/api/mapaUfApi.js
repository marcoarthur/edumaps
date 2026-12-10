// src/features/mapa-uf/api/mapaUfApi.js
// #825 (GE-01): espelha GET /api/redes/mapa-uf e /api/redes/mapa-uf/malha
// (Controller::SchoolNetwork#mapa_uf, #mapa_uf_malha).
import { apiClient } from "@/shared/api/client.js";

/**
 * Os municípios da UF no indicador (e na etapa), com a classe, a legenda e a
 * concentração. #826: a rede (municipal, a padrão, ou estadual).
 */
export function getMapaUf({ uf, indicador = null, etapa = null, rede = null }) {
  const q = new URLSearchParams({ uf });
  if (rede && rede !== "municipal") q.set("rede", rede);
  if (indicador) q.set("indicador", indicador);
  if (etapa) q.set("etapa", etapa);
  return apiClient.get(`/api/redes/mapa-uf?${q}`);
}

/** O GeoJSON dos municípios da UF. */
export function getMalhaUf(uf) {
  return apiClient.get(`/api/redes/mapa-uf/malha?${new URLSearchParams({ uf })}`);
}
