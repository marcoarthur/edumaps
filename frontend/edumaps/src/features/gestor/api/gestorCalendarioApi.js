// src/features/gestor/api/gestorCalendarioApi.js
//
// #1029: o calendário da escola. Espelha EduMaps::Controller::GestorCalendario
// (/api/gestor/:cod_inep/calendario). Só leitura.
import { apiClient } from "@/shared/api/client.js";
import { salvarDownload } from "@/shared/api/salvarDownload.js";

const BASE = (inep) => `/api/gestor/${inep}/calendario`;

/** { escola, hoje, de, ate, atrasados, itens, resumo } */
export function getCalendario(inep, { de, ate } = {}) {
  return apiClient.get(BASE(inep), { ...(de ? { de } : {}), ...(ate ? { ate } : {}) });
}

/** Baixa o .ics (de 30 dias atrás a um ano adiante) para a agenda do celular. */
export function baixarCalendarioIcs(inep) {
  return apiClient.download(`${BASE(inep)}/ics`).then(salvarDownload);
}
