// src/features/gestor/api/gestorManutencaoApi.js
//
// #718 (épico #712): o plano de manutenção da escola.
// Espelha EduMaps::Controller::GestorManutencao — /api/gestor/:cod_inep/manutencao.
import { apiClient } from "@/shared/api/client.js";

const BASE = (inep) => `/api/gestor/${inep}/manutencao`;

/** Sincroniza (Censo e inventário) e lista as necessidades. */
export function getManutencao(inep) {
  return apiClient.get(BASE(inep));
}

export function criarNecessidade(inep, body) {
  return apiClient.post(BASE(inep), body);
}

/** { custo_estimado, fonte_recurso, descricao, descartar, motivo_descarte } (só os presentes). */
export function atualizarNecessidade(inep, id, body) {
  return apiClient.put(`${BASE(inep)}/${id}`, body);
}

/** { plano_id, prazo? } -> a ação no objetivo "Manutenção e infraestrutura". */
export function virarAcao(inep, id, body) {
  return apiClient.post(`${BASE(inep)}/${id}/acao`, body);
}
