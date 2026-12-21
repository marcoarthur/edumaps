// src/features/gestor/api/gestorAutoavaliacaoApi.js
//
// #1033: a autoavaliação da escola pelo Indique. Espelha
// EduMaps::Controller::GestorAutoavaliacao.
import { apiClient } from "@/shared/api/client.js";

const BASE = (inep) => `/api/gestor/${inep}/autoavaliacao`;

/** { ano_atual, catalogo, anos: [{ ano, situacao, dimensoes_registradas, prioridades, no_plano, cores }] } */
export function getAutoavaliacoes(inep) {
  return apiClient.get(BASE(inep));
}

/** O registro do ano, com o catálogo. */
export function getAutoavaliacao(inep, ano) {
  return apiClient.get(`${BASE(inep)}/${ano}`);
}

/** Grava o registro do ano (cria se não existe). */
export function salvarAutoavaliacao(inep, ano, registro) {
  return apiClient.put(`${BASE(inep)}/${ano}`, registro);
}

export function concluirAutoavaliacao(inep, ano) {
  return apiClient.post(`${BASE(inep)}/${ano}/concluir`, {});
}

export function reabrirAutoavaliacao(inep, ano) {
  return apiClient.post(`${BASE(inep)}/${ano}/reabrir`, {});
}

/** { prioridades?: [id], plano_id? | novo: 1 } → { plano_id, levadas } */
export function levarAoPlano(inep, ano, corpo) {
  return apiClient.post(`${BASE(inep)}/${ano}/levar-ao-plano`, corpo);
}
