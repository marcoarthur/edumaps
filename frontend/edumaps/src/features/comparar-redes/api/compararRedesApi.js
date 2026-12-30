// src/features/comparar-redes/api/compararRedesApi.js
// #648 (QG-04 da P5): espelha GET /api/redes/comparar (Controller::SchoolNetwork#comparar).
import { apiClient } from "@/shared/api/client.js";

/**
 * As redes municipais da UF lado a lado.
 * @param {{ uf: string, ano?: number|null, porte?: string|null }} p
 */
export function getCompararRedes({ uf, ano = null, porte = null, anoRepasse = null, anoMinimos = null }) {
  const q = new URLSearchParams({ uf });
  if (ano) q.set("ano", String(ano));
  if (porte) q.set("porte", porte);
  if (anoRepasse) q.set("ano_repasse", String(anoRepasse));   // #723
  if (anoMinimos) q.set("ano_minimos", String(anoMinimos));   // #770
  return apiClient.get(`/api/redes/comparar?${q}`);
}

/** #797 (DU-01): as prefeituras da UF com o PDDE retido pela pendência da prefeitura (e a linha do país). */
export function getPddeRetido({ uf, porte = null, exercicio = null }) {
  const q = new URLSearchParams({ uf });
  if (porte) q.set("porte", porte);
  if (exercicio) q.set("exercicio", exercicio);   // #810
  return apiClient.get(`/api/redes/pdde-retido?${q}`);
}

/** #1121 (EQ-01): os efetivos da folha de cada rede da UF (PNE, estratégia 18.1), só contagens. */
export function getEfetivos({ uf, porte = null, ano = null }) {
  const q = new URLSearchParams({ uf });
  if (porte) q.set("porte", porte);
  if (ano) q.set("ano", String(ano));
  return apiClient.get(`/api/redes/efetivos?${q}`);
}

/** #1117 (BP-02): o indício de acúmulo na folha, só as contagens de cada rede da UF. */
export function getAcumulo({ uf, porte = null, ano = null }) {
  const q = new URLSearchParams({ uf });
  if (porte) q.set("porte", porte);
  if (ano) q.set("ano", String(ano));
  return apiClient.get(`/api/redes/acumulo?${q}`);
}
