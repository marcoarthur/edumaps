// src/features/gestor/api/gestorPddeApi.js
//
// #714 (épico #712, o dinheiro da escola): a UEx da escola.
// Espelha EduMaps::Controller::GestorPdde — base /api/gestor/:cod_inep/pdde/uex,
// todas as rotas exigem a sessão do gestor da própria escola.

import { apiClient } from "@/shared/api/client.js";
import { salvarDownload } from "@/shared/api/salvarDownload.js";   // os CSV salvam o arquivo

const BASE = (inep) => `/api/gestor/${inep}/pdde/uex`;

/** A ligação que vale, a sugestão e o histórico. */
export function getUex(inep) {
  return apiClient.get(BASE(inep));
}

/** As UEx do município da escola, por nome ou CNPJ. */
export function buscarUex(inep, q = "") {
  return apiClient.get(`${BASE(inep)}/alternativas`, q ? { q } : undefined);
}

/** { cnpj_uex } confirma ou escolhe outra; { sem_uex: true } marca que a escola não tem UEx. */
export function confirmarUex(inep, body) {
  return apiClient.put(BASE(inep), body);
}

/** #715: a linha do tempo dos repasses do PDDE da escola. */
export function getLinhaDoTempo(inep) {
  return apiClient.get(`/api/gestor/${inep}/pdde/linha-do-tempo`);
}

/** #716: recebido × planejado × executado por fonte e o saldo parado (ano opcional). */
export function getExecucao(inep, ano = null) {
  return apiClient.get(`/api/gestor/${inep}/pdde/execucao`, ano ? { ano } : undefined);
}

/** #717: a prestação de contas assistida (ano opcional). */
export function getPrestacao(inep, ano = null) {
  return apiClient.get(`/api/gestor/${inep}/pdde/prestacao`, ano ? { ano } : undefined);
}

/** #717: o relatório (JSON) do exercício. */
export function getPrestacaoRelatorio(inep, ano) {
  return apiClient.get(`/api/gestor/${inep}/pdde/prestacao/relatorio`, { ano });
}

/** #717: baixa o CSV do relatório. */
export function baixarPrestacaoCsv(inep, ano) {
  return apiClient.download(`/api/gestor/${inep}/pdde/prestacao/relatorio`, { ano, formato: "csv" }).then(salvarDownload);
}
