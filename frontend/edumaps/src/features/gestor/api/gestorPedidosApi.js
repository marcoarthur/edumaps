// src/features/gestor/api/gestorPedidosApi.js
//
// #1031: os pedidos da rede à escola. Espelha EduMaps::Controller::GestorPedidos.
import { apiClient } from "@/shared/api/client.js";

/** { confirmada, hoje, resumo, pedidos } (a conta não confirmada: { confirmada: 0, abertos }) */
export function getPedidos(inep) {
  return apiClient.get(`/api/gestor/${inep}/pedidos`);
}

/** Responde: { resposta, documento_id? } */
export function responderPedido(inep, id, { resposta, documento_id }) {
  return apiClient.post(`/api/gestor/${inep}/pedidos/${id}/responder`, { resposta, ...(documento_id ? { documento_id } : {}) });
}
