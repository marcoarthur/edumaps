// src/features/gestor/api/gestorFormacoesApi.js
//
// #993 (rodada PD, PD-06): a trilha curta de formação em gestão. Espelha
// GET /api/gestor/:cod_inep/formacoes (só o gestor da escola).
import { apiClient } from "@/shared/api/client.js";

/** { aviso, formacoes: [{ id, nome, ofertante, url, carga_horaria, modalidade, modalidade_rotulo, gratuito, escopo, sg_uf?, fonte, conferido_em, antiga, oitenta_ou_mais, observacao? }] } */
export function getFormacoes(inep) {
  return apiClient.get(`/api/gestor/${inep}/formacoes`);
}
