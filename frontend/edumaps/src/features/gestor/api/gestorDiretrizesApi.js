// src/features/gestor/api/gestorDiretrizesApi.js
//
// Espelha EduMaps::Controller::GestorDiretrizes (#840, épico #837): o que as
// normas do PDDE dizem sobre a ação. Exige sessão do gestor (Bearer).

import { apiClient } from "@/shared/api/client.js";

const BASE = (inep) => `/api/gestor/${inep}/diretrizes`;

/** As destinações que a escola recebeu no exercício, com as normas vigentes. */
export function getDestinacoes(inep, exercicio) {
  return apiClient.get(`${BASE(inep)}/destinacoes`, { exercicio });
}

/** Cria a consulta (202, situacao "pendente"); o job responde depois. */
export function criarConsulta(inep, { acao, destinacao, exercicio }) {
  return apiClient.post(`${BASE(inep)}/consultas`, { acao, destinacao, exercicio });
}

export function getConsulta(inep, id) {
  return apiClient.get(`${BASE(inep)}/consultas/${id}`);
}

/** { decisao: "confirmada"|"seguir_apesar", motivo?, acao_id?, reuniao_id? } */
export function decidirConsulta(inep, id, decisao) {
  return apiClient.put(`${BASE(inep)}/consultas/${id}/decisao`, decisao);
}
