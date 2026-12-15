// src/features/gestor/api/gestorIdebEsperadoApi.js
//
// #891 (IE-03, D5 revista): o IDEB da própria escola contra o esperado pelo
// contexto. Espelha GET /api/gestor/:cod_inep/ideb-esperado (só o gestor da
// escola).
import { apiClient } from "@/shared/api/client.js";

/** { versao, aviso, faixas, casos, etapas: [{ etapa, rotulo, ano, escola?, sem_modelo?, modelo?, aviso_fraco?, aviso_edicoes? }] } */
export function getIdebEsperadoEscola(inep) {
  return apiClient.get(`/api/gestor/${inep}/ideb-esperado`);
}
