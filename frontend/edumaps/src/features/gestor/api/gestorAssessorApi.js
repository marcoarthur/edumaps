// src/features/gestor/api/gestorAssessorApi.js
//
// #855/#856 (épico #854): o assessor do gestor.
// Espelha EduMaps::Controller::GestorAssessor — /api/gestor/:cod_inep/assessor.
import { apiClient } from "@/shared/api/client.js";

const BASE = (inep) => `/api/gestor/${inep}/assessor`;

/** { versao, perfil, apontes }: lê o perfil e dispara as regras. */
export function getAssessor(inep) {
  return apiClient.get(BASE(inep));
}

/** Dispensar com o motivo: não volta enquanto o dado não mudar. */
export function dispensarAponte(inep, id, motivo) {
  return apiClient.put(`${BASE(inep)}/apontes/${id}/desfecho`, { motivo });
}

/** { plano_id, descricao, prazo?, fonte_recurso?, natureza? } -> a ação no plano. */
export function aponteVirarAcao(inep, id, body) {
  return apiClient.post(`${BASE(inep)}/apontes/${id}/acao`, body);
}

/** { descricao, categoria? } -> a necessidade no plano de manutenção. */
export function aponteVirarNecessidade(inep, id, body) {
  return apiClient.post(`${BASE(inep)}/apontes/${id}/necessidade`, body);
}
