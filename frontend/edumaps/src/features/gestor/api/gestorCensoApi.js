// src/features/gestor/api/gestorCensoApi.js
//
// #1030: a conferência do Censo da escola. Espelha
// EduMaps::Controller::GestorCenso (/api/gestor/:cod_inep/censo). Só leitura.
import { apiClient } from "@/shared/api/client.js";

/** { escola, atual, anterior, avisos, matriculas, quantidades, infraestrutura, proximo_censo, regra } */
export function getConferenciaCenso(inep) {
  return apiClient.get(`/api/gestor/${inep}/censo`);
}
