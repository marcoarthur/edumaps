// src/features/gestor/api/gestorEquipeApi.js
//
// #1116 (BP-01): a equipe da escola pela folha do SIOPE. Espelha
// EduMaps::Controller::GestorEquipe (/api/gestor/:cod_inep/equipe).
import { apiClient } from "@/shared/api/client.js";

/** { tem_folha, ano, anos, mes, mes_nome, escola, rede, tambem_em_outra, metodo, como, aviso } */
export function getEquipeEscola(inep, ano = null) {
  return apiClient.get(`/api/gestor/${inep}/equipe${ano ? `?ano=${ano}` : ""}`);
}
