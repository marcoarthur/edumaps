// src/features/fontes/api/fontesApi.js
//
// Catálogo público das fontes (#428). Uma busca por carga de página: todos
// os selos de fonte da tela compartilham a mesma promessa.
import { apiClient } from "@/shared/api/client.js";

let promessa = null;

/** @returns {Promise<Array<object>>} */
export function getFontes() {
  if (!promessa) {
    promessa = apiClient.get("/api/fontes").catch((err) => {
      promessa = null; // tenta de novo na próxima tela
      throw err;
    });
  }
  return promessa;
}

/**
 * A versão do eduBR (o motor dos relatórios) que o serviço analítico usa
 * (#1091). `null` quando o serviço não responde: a página segue sem a linha.
 * @returns {Promise<object|null>}
 */
export function getMotor() {
  return apiClient.get("/api/fontes/motor").catch(() => null);
}

/** Só para testes: esquece a promessa guardada. */
export function _resetFontes() {
  promessa = null;
}
