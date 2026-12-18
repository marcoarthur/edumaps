// src/features/gestor/api/gestorGestaoCensoApi.js
//
// #992 (rodada PD, PD-02): a gestão da escola no Censo, ao lado da rede.
// Espelha GET /api/gestor/:cod_inep/gestao-censo (só o gestor da escola).
import { apiClient } from "@/shared/api/client.js";

/** { ano, aviso, escola: { gestores, diretores }, rede, uf, itens: [{ chave, rotulo, escola, rede, uf }], acesso? } ou { sem_registro, aviso } */
export function getGestaoCenso(inep) {
  return apiClient.get(`/api/gestor/${inep}/gestao-censo`);
}
