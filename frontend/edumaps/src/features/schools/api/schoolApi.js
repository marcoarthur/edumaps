// src/features/schools/api/schoolApi.js
//
// Espelha EduMaps::Plugin::API::School / EduMaps::Controller::School.
// Nenhum outro arquivo da feature chama fetch/apiClient diretamente —
// tudo passa por aqui, o que torna trivial mockar em testes e trocar
// de endpoint sem tocar em componentes.
import { apiClient } from "@/shared/api/client.js";
import { salvarDownload } from "@/shared/api/salvarDownload.js";   // os CSV salvam o arquivo

const BASE = "/api/school";

/**
 * @param {{ escola?: string, municipio?: string, limit?: number }} params
 * @returns {Promise<Array<object>>}
 */
export function searchSchools({ escola, municipio, limit } = {}) {
  return apiClient.get(`${BASE}/search`, { escola, municipio, limit });
}

export function getSchoolInfo(codInep) {
  return apiClient.get(`${BASE}/${codInep}/info`);
}

/**
 * Obtém a folha de pagamento (payroll) de uma escola para um determinado mês/ano.
 * @param {string|number} codInep - Código INEP da escola (8 dígitos)
 * @param {string} date - Mês/ano no formato "MM-YYYY" (padrão: "10-2025")
 * @returns {Promise<Array<Object>>} Lista de registros de pagamento
 */
export function getSchoolPayroll(codInep, date = "10-2025") {
  return apiClient.get(`${BASE}/${codInep}/payroll`, { date });
}

/** #1122 (EQ-02): a equipe da escola na folha, só contagens. */
export function getEquipePublica(codInep, ano = null) {
  return apiClient.get(`${BASE}/${codInep}/equipe${ano ? `?ano=${ano}` : ""}`);
}

export function getSchoolPanelData(codInep) {
  return apiClient.get(`${BASE}/${codInep}/panel/info`);
}

/**
 * Resumo financeiro da escola (custos/profissionais ao longo do tempo +
 * custos por categoria). Fonte: clean.remuneracao_municipal.
 * @param {string|number} codInep
 * @returns {Promise<{ escola: { codigo_inep, nome },
 *   series: Array<{ ano, mes, mes_num, total_salario, total_profissionais }>,
 *   categorias: Array<{ categoria, tipo, total_salario, total_profissionais }> }>}
 */
export function getSchoolFinance(codInep, ano = null) {
  // #491: um ano (exercício) por vez; sem o ano, o mais recente.
  const q = ano ? `?ano=${encodeURIComponent(ano)}` : "";
  return apiClient.get(`${BASE}/${codInep}/finance${q}`);
}

// ---------------------------------------------------------------------------
// SIOPE (remuneração municipal) — disparo assíncrono pelo painel financeiro
// ---------------------------------------------------------------------------

/**
 * Enfileira o download do SIOPE para a escola/ano (exige sessão do gestor).
 * @returns {Promise<{ task: string, job_id: number, ano: number }>}
 */
export function requestSchoolSiope(codInep, ano) {
  return apiClient.post(`/api/gestor/${codInep}/financeiro/siope`, { ano });
}
// Acompanhamento de jobs Minion: implementação compartilhada em
// shared/api/taskProgress.js (reusada por SIOPE, OSM, etc.).
export { getJobProgress, watchJobProgress } from "@/shared/api/taskProgress.js";

/**
 * Busca paginada de escolas com suporte a paginação server‑side.
 *
 * O endpoint retorna a estrutura:
 *   {
 *     data: [ ...schools ],
 *     meta: {
 *       current_page,   // número da página atual
 *       per_page,       // itens por página
 *       total_entries,  // total de registros na busca (sem paginação)
 *       total_pages     // última página
 *     }
 *   }
 *
 * @param {Object} params
 * @param {string} [params.escola] - Nome da escola (mínimo 3 caracteres)
 * @param {string} [params.municipio] - Município (mínimo 3 caracteres)
 * @param {number|string} [params.codigo_ibge] - Município escolhido no autocompletar (7 dígitos); filtra só ele
 * @param {number} [params.page=1] - Número da página (>= 1)
 * @param {number} [params.per_page=10] - Itens por página (1 a 500)
 * @returns {Promise<{ data: Array<object>, meta: object }>}
 */
export function searchPaginatedSchools({
  escola,
  municipio,
  codigo_ibge,
  page = 1,
  per_page = 10,
} = {}) {
  return apiClient.get(`${BASE}/search/pageable`, {
    escola,
    municipio,
    codigo_ibge,
    page,
    per_page,
  });
}

/** #610 (QE-01 da P2): a folha detalhada de toda a rede municipal (escolas e Secretaria) do município da escola, no mês. */
export function getRedePayroll(codInep, date = "10-2025") {
  return apiClient.get(`${BASE}/${codInep}/payroll/rede`, { date });
}

/** #585 (QE-01 da P2): a folha detalhada do total da Secretaria do município da escola, no mês. */
export function getSecretariaPayroll(codInep, date = "10-2025") {
  return apiClient.get(`${BASE}/${codInep}/payroll/secretaria`, { date });
}

// ---------------------------------------------------------------------------
// #614 (QF-01 da P2): o painel financeiro da rede municipal pelo município
// ---------------------------------------------------------------------------

/** O painel da rede (o mesmo do /finance da escola sem folha própria). */
export function getCityFinance(codigoIbge, ano = null) {
  const q = ano ? `?ano=${encodeURIComponent(ano)}` : "";
  return apiClient.get(`/api/city/${codigoIbge}/finance${q}`);
}

/** Os anos com folha da rede municipal (para o link do perfil da rede). */
export function getCityFinanceAnos(codigoIbge) {
  return apiClient.get(`/api/city/${codigoIbge}/finance/anos`);
}

/** A folha da rede municipal inteira no mês, pelo município. */
export function getCityRedePayroll(codigoIbge, date = "10-2025") {
  return apiClient.get(`/api/city/${codigoIbge}/payroll/rede`, { date });
}

/** #429 (AN-10 da P3): o mercado em volta da escola, num raio de 500, 1000 ou 2000 m. */
export function getSchoolMercado(codInep, raio = 1000) {
  return apiClient.get(`${BASE}/${codInep}/mercado`, { raio });
}

/** #634 (fase 2 da #429): o mercado em volta de um ponto do mapa. */
export function getMercadoPonto(lat, lon, raio = 1000, inep = null) {
  // #1088 (MV-02): com a escola, o ponto é o lugar marcado para ela
  return apiClient.get("/api/mercado", { lat, lon, raio, ...(inep ? { inep } : {}) });
}

/** #634: a caixa e o nome do município (para enquadrar o mapa). */
export function getMercadoMunicipio(codigoIbge) {
  return apiClient.get(`/api/mercado/municipio/${codigoIbge}`);
}

/** #634: os setores do Censo 2022 na caixa visível, com o valor da camada. */
export function getMercadoSetores(bbox, camada) {
  return apiClient.get("/api/mercado/setores", { bbox: bbox.join(","), camada });
}

/** #641 (QM-03 da P3): as escolas da caixa visível que oferecem a etapa da camada. */
export function getMercadoEscolas(bbox, camada) {
  return apiClient.get("/api/mercado/escolas", { bbox: bbox.join(","), camada });
}

/** #645 (QV-03 da P6): as crianças do município longe de uma escola com a etapa da camada. */
export function getMercadoLonge(codigoIbge, camada) {
  return apiClient.get(`/api/mercado/longe/${codigoIbge}`, { camada });
}

/** #722: o dinheiro da educação no município (página pública, só dado público). */
// #810: e o exercício do PDDE retido (exercicio_pdde)
const paramsDinheiro = (anoExecucao, exercicioPdde) => ({
  ...(anoExecucao ? { ano_execucao: anoExecucao } : {}), ...(exercicioPdde ? { exercicio_pdde: exercicioPdde } : {}) });
export function getCityDinheiro(codigoIbge, anoExecucao = null, exercicioPdde = null) {
  return apiClient.get(`/api/city/${codigoIbge}/dinheiro`, paramsDinheiro(anoExecucao, exercicioPdde));
}

/** #722: o CSV da página, com o mesmo exercício da execução. */
export function baixarCityDinheiroCsv(codigoIbge, anoExecucao = null, exercicioPdde = null) {
  return apiClient.download(`/api/city/${codigoIbge}/dinheiro.csv`, paramsDinheiro(anoExecucao, exercicioPdde)).then(salvarDownload);
}

/** #780 (DS-03): a evolução das matrículas da escola nas edições do Censo. */
export function getSchoolMatriculas(codInep) {
  return apiClient.get(`${BASE}/${codInep}/matriculas`);
}

/** #798 (DU-02): as escolas públicas vizinhas da escola, por etapa (raio 500, 1000 ou 2000 m). */
export function getSchoolMatriculasVizinhas(codInep, raio = 1000) {
  return apiClient.get(`${BASE}/${codInep}/matriculas/vizinhas`, { raio });
}
