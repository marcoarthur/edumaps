// src/features/chat/api/chatApi.js
//
// Espelha EduMaps::Plugin::API::Chat + POST /api/chat/ask + GET /api/chat/progress.
// Todo fetch passa por aqui para permitir mock simples nos testes.

import { apiClient } from "@/shared/api/client.js";

/**
 * Enfileira a pergunta ao Assistente do Censo (chat NL->SQL) na fila
 * dedicada 'analytics' e devolve 202 + Location para polling/SSE.
 *
 * Exige sessão de gestor (Bearer); sem ela, 401. O escopo da consulta
 * (escola, município, UF) vem SEMPRE da escola do gestor da sessão, no
 * servidor — o cliente não envia contexto (#224).
 *
 * @param {Object} payload
 * @param {string} payload.pergunta - Pergunta do gestor (máx. 500 chars).
 * @returns {Promise<{ task: string, job_id: number }>}
 */
export function askChat(payload) {
  return apiClient.post("/api/chat/ask", payload);
}

/**
 * Snapshot JSON do job (polling simples) ou SSE (Accept: text/event-stream).
 * Sem o header `Accept: text/event-stream`, devolve JSON com { state, error? }.
 * Exige sessão (401 sem ela); job de outro gestor -> 404.
 *
 * @param {string|number} jobId
 * @returns {Promise<{ state: string, error?: string, result?: object }>}
 */
export function getChatProgress(jobId) {
  return apiClient.get("/api/chat/progress", { job_id: jobId });
}

/**
 * Versão SSE (EventSource) do progresso — útil para UI reativa.
 * Retorna um EventSource que emite eventos 'progress' até estado terminal.
 *
 * Atenção (#224): a rota exige `Authorization: Bearer`, que o EventSource
 * nativo não envia — com a sessão por token esta função recebe 401. A tela
 * usa o polling (`getChatProgress`).
 *
 * @param {string|number} jobId
 * @returns {EventSource}
 */
export function getChatProgressStream(jobId) {
  const url = new URL("/api/chat/progress", window.location.origin);
  url.searchParams.set("job_id", jobId);
  const es = new EventSource(url.toString(), { withCredentials: true });
  return es;
}

/**
 * Salva a conversa atual do gestor logado.
 * @param {Object} payload
 * @param {string} [payload.titulo] - Título opcional para a conversa
 * @param {Array} payload.messages - Array de mensagens { role, content, meta }
 * @returns {Promise<{ id: number }>}
 */
export function saveConversa(payload) {
  return apiClient.post("/api/chat/conversas", payload);
}

/**
 * #1128 (HC-01): as mensagens novas no fim de uma conversa salva do gestor.
 * @param {string|number} id
 * @param {{ messages: Array, titulo?: string }} payload
 * @returns {Promise<{ id: number, novas: number }>}
 */
export function continuarConversa(id, payload) {
  return apiClient.post(`/api/chat/conversas/${id}/mensagens`, payload);
}

/**
 * Lista conversas do gestor logado (paginado).
 * @param {Object} params
 * @param {number} [params.page=1]
 * @param {number} [params.per_page=20]
 * @param {string} [params.from] - Data inicial (YYYY-MM-DD)
 * @param {string} [params.to] - Data final (YYYY-MM-DD)
 * @returns {Promise<{ items: Array, page: number, per_page: number, total: number, total_pages: number }>}
 */
export function listConversas(params = {}) {
  return apiClient.get("/api/chat/conversas", params);
}

/**
 * Obtém detalhes de uma conversa específica.
 * @param {string|number} id
 * @returns {Promise<{ id, titulo, created_at, updated_at, messages: Array }>}
 */
export function getConversa(id) {
  return apiClient.get(`/api/chat/conversas/${id}`);
}

/**
 * Exclui uma conversa do gestor logado.
 * @param {string|number} id
 * @returns {Promise<void>}
 */
export function deleteConversa(id) {
  return apiClient.delete(`/api/chat/conversas/${id}`);
}

/**
 * Busca full-text no conteúdo das mensagens.
 * @param {Object} params
 * @param {string} params.q - Termo de busca
 * @param {number} [params.page=1]
 * @param {number} [params.per_page=20]
 * @returns {Promise<{ items: Array, page: number, per_page: number, total: number, total_pages: number }>}
 */
export function searchConversas(params) {
  return apiClient.get("/api/chat/conversas/search", params);
}

/**
 * Obtém dias com conversas no intervalo para o calendário.
 * @param {Object} params
 * @param {string} params.from - Data inicial (YYYY-MM-DD)
 * @param {string} params.to - Data final (YYYY-MM-DD)
 * @returns {Promise<{ [date: string]: number }>}
 */
export function getCalendar(params) {
  return apiClient.get("/api/chat/conversas/calendar", params);
}

/**
 * Exporta conversas selecionadas ou todas para Markdown.
 *
 * Precisa passar por `apiClient.download`: a rota é protegida por
 * `_require_gestor`, que só aceita o header `Authorization: Bearer`. Um
 * `fetch` cru com `credentials: "include"` manda só o cookie e tomava 401.
 * O nome do arquivo vem do `Content-Disposition` do backend.
 *
 * @param {Object} params
 * @param {Array<number>} [params.ids] - IDs das conversas a exportar
 * @param {boolean} [params.all] - Se true, exporta todas
 * @param {string} [params.from] - Recorte por dia (YYYY-MM-DD), como na lista
 * @param {string} [params.to]
 * @param {string} [params.tz] - Fuso IANA em que o dia é contado
 * @param {string} [params.q] - Recorte pela busca (as que casam, sem limite)
 * @returns {Promise<{blob: Blob, filename: string}>}
 */
export function exportConversas(params) {
  const qs = new URLSearchParams();
  if (params.ids?.length) {
    // `ids=` repetido, e NÃO `ids[]`: o `to_hash` do Mojolicious não
    // converte a notação de colchete, então `?ids[]=1` chega no backend
    // como chave inexistente e o filtro é ignorado — o export saía com
    // todas as conversas. (`ids` sem colchete também quebrava com 500,
    // por causa do `id` ambíguo do JOIN com `mensagens`; ambos corrigidos
    // no backend.)
    params.ids.forEach(id => qs.append("ids", id));
  }
  if (params.all) {
    qs.set("all", "1");
  }
  for (const k of ["from", "to", "tz", "q"]) {
    if (params[k]) qs.set(k, params[k]);
  }
  // a query vai no path: `download` faz `searchParams.set`, que não
  // repete chave.
  const query = qs.toString();
  return apiClient.download(
    `/api/chat/conversas/export${query ? `?${query}` : ""}`
  );
}

/**
 * Extrai o SQL do payload final do job (se houver).
 * @param {object} jobResult
 * @returns {string|null}
 */
export function extractSql(jobResult) {
  return jobResult?.sql ?? null;
}

/**
 * Extrai a resposta textual do job.
 * @param {object} jobResult
 * @returns {string|null}
 */
export function extractResposta(jobResult) {
  return jobResult?.resposta ?? null;
}

/**
 * Extrai o resultado tabular do job.
 * @param {object} jobResult
 * @returns {object|null}
 */
export function extractResultado(jobResult) {
  return jobResult?.resultado ?? null;
}

/**
 * Extrai as tabelas de origem (clean./analytics.) usadas na consulta.
 * @param {object} jobResult
 * @returns {string[]}
 */
export function extractOrigem(jobResult) {
  return Array.isArray(jobResult?.origem) ? jobResult.origem : [];
}

/**
 * #818: o modelo que respondeu ({provider, model}) ou null. O Ollama é o
 * modelo local; os demais, remotos.
 * @param {object} jobResult
 * @returns {{provider: string, model: string, local: boolean}|null}
 */
export function extractLlm(jobResult) {
  const l = jobResult?.llm;
  const um = (v) => (Array.isArray(v) ? v[0] : v);
  const provider = um(l?.provider), model = um(l?.model), motivo = um(l?.motivo) ?? "";
  if (!provider || !model || provider === "mock") return null;
  return { provider, model, local: provider === "ollama", motivo };
}

const NOME_PROVEDOR = { ollama: "Ollama", gemini: "Gemini", openai: "OpenAI", groq: "Groq" };

/**
 * O aviso (toast, não erro) quando o provedor foi escolhido no modo automático
 * (#815): o modelo e o provedor que responderam e por quê. Com o provedor
 * escolhido no Painel ou no ambiente, nada (é o que o administrador pediu).
 * @param {{provider: string, model: string, local: boolean, motivo: string}|null} llm
 * @returns {string|null}
 */
export function avisoLlm(llm) {
  if (!llm || !String(llm.motivo).startsWith("auto:")) return null;
  const quem = `${llm.model} (${NOME_PROVEDOR[llm.provider] ?? llm.provider}, ${llm.local ? "modelo local" : "modelo remoto"})`;
  const m = llm.motivo;
  const porque = /falhou na chamada/.test(m) ? "o modelo local falhou nesta pergunta, e ela foi refeita no provedor remoto."
    : /fora do ar/.test(m) ? "o modelo local estava fora do ar, e foi usado o provedor remoto."
    : /ausente/.test(m) ? "o modelo local não tem o modelo configurado, e foi usado o provedor remoto."
    : "no modo automático, o modelo local é usado quando está disponível; o provedor remoto fica de reserva.";
  return `Resposta gerada por ${quem}: ${porque}`;
}

/**
 * Extrai a spec do gráfico (estilo Plotly `{data, layout}`) gerada pelo R,
 * ou null. A validação do formato fica em utils/chatGrafico.js.
 * @param {object} jobResult
 * @returns {object|null}
 */
export function extractChart(jobResult) {
  const c = jobResult?.chart;
  return c && typeof c === "object" && !Array.isArray(c) ? c : null;
}

/**
 * #1095: todas as consultas da resposta, quem redigiu e os números do texto
 * que não aparecem em nenhum resultado.
 * @param {object} jobResult
 * @returns {{consultas: object[], redacao: string, numeros_sem_fonte: string[]}}
 */
export function extractConferencia(jobResult) {
  return {
    consultas: Array.isArray(jobResult?.consultas) ? jobResult.consultas : [],
    redacao: jobResult?.redacao ?? "modelo",
    numeros_sem_fonte: Array.isArray(jobResult?.numeros_sem_fonte) ? jobResult.numeros_sem_fonte : [],
  };
}

/**
 * Extrai as linhas/colunas do resultado.
 * @param {object} jobResult
 * @returns {{linhas: number, colunas: number}}
 */
export function extractMeta(jobResult) {
  return {
    linhas: jobResult?.linhas ?? 0,
    colunas: jobResult?.colunas ?? 0,
  };
}