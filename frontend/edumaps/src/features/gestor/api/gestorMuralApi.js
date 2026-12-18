// src/features/gestor/api/gestorMuralApi.js
//
// #953/#955 (épico #962): o Mural Público da Escola, lado do gestor.
// Espelha EduMaps::Controller::GestorMural — /api/gestor/:cod_inep/mural.
import { apiClient } from "@/shared/api/client.js";

const BASE = (inep) => `/api/gestor/${inep}/mural`;
const ITEM = (inep, tipo, id) => `${BASE(inep)}/${tipo}/${id}`;

/** { contador: { publicados, publicaveis, nao_publicados, por_tipo }, entradas: [{ tipo, origem_id, estado, ... }] } */
export function getMuralPainel(inep) {
  return apiClient.get(BASE(inep));
}

/** { publicado, estado?, publicado_em?, primeira_publicacao?, previa: { conteudo, pode, problemas, motivo, campos? } } */
export function getMuralItem(inep, tipo, id) {
  return apiClient.get(ITEM(inep, tipo, id));
}

export function publicarNoMural(inep, tipo, id) {
  return apiClient.post(`${ITEM(inep, tipo, id)}/publicar`, {});
}

export function despublicarDoMural(inep, tipo, id) {
  return apiClient.post(`${ITEM(inep, tipo, id)}/despublicar`, {});
}

/** #957: { prazo_dias, contestacoes: [{ id, texto, resposta, titulo, em, prazo, respondida_em }] } */
export function getContestacoes(inep) {
  return apiClient.get(`${BASE(inep)}/contestacoes`);
}

/** #957: a resposta é pública (passa pelo filtro de dados pessoais: 422). */
export function responderContestacao(inep, id, resposta) {
  return apiClient.post(`${BASE(inep)}/contestacoes/${id}/responder`, { resposta });
}

/** O que só o Mural usa (ação: responsavel_cargo, mostrar_nome, resumo_publico). Devolve o mesmo que getMuralItem. */
export function salvarCamposMural(inep, tipo, id, campos) {
  return apiClient.put(`${ITEM(inep, tipo, id)}/campos`, campos);
}

// ---------------------------------------------------------------------------
// #980 (rodada PZ): a identidade da escola no Mural (a capa, os links, a retirada)
// ---------------------------------------------------------------------------

/** { capa: {id, largura, altura, texto_alt, retirada, pedidos}|null, links: [{rede, url}], redes, redes_permitidas, regras, aviso_links } */
export function getMuralIdentidade(inep) {
  return apiClient.get(`${BASE(inep)}/identidade`);
}

/** Grava a lista inteira de links ([{ rede, url }]). Devolve o mesmo que getMuralIdentidade. */
export function salvarMuralLinks(inep, links) {
  return apiClient.put(`${BASE(inep)}/identidade/links`, { links });
}

/** A capa: o arquivo já reduzido (Blob JPEG ou WebP), o texto alternativo e a declaração. */
export function enviarMuralCapa(inep, { blob, nome, texto_alt, declaracao }) {
  const form = new FormData();
  form.append("imagem", blob, nome);
  form.append("texto_alt", texto_alt);
  form.append("declaracao", declaracao ? "1" : "0");
  return apiClient.upload(`${BASE(inep)}/identidade/capa`, form);
}

/** O arquivo da imagem com a sessão (a prévia, inclusive retirada): { blob }. */
export function baixarMuralImagem(inep, id) {
  return apiClient.download(`${BASE(inep)}/imagens/${id}`);
}

/** Repõe a imagem retirada por pedido (a retirada pela rede só a rede repõe: 403). */
export function reporMuralImagem(inep, id) {
  return apiClient.post(`${BASE(inep)}/imagens/${id}/repor`, {});
}

export function apagarMuralImagem(inep, id) {
  return apiClient.delete(`${BASE(inep)}/imagens/${id}`);
}

// ---------------------------------------------------------------------------
// #981 (rodada PZ): a galeria (até 12 imagens, ligadas ou não a uma entrada)
// ---------------------------------------------------------------------------

/** Uma imagem nova na galeria. entrada_id e data_foto são opcionais. Devolve o mesmo que getMuralIdentidade. */
export function enviarMuralGaleria(inep, { blob, nome, texto_alt, declaracao, entrada_id, data_foto }) {
  const form = new FormData();
  form.append("imagem", blob, nome);
  form.append("texto_alt", texto_alt);
  form.append("declaracao", declaracao ? "1" : "0");
  if (entrada_id) form.append("entrada_id", String(entrada_id));
  if (data_foto) form.append("data_foto", data_foto);
  return apiClient.upload(`${BASE(inep)}/identidade/galeria`, form);
}

/** Muda o texto alternativo, a entrada ligada (null: nenhuma) ou a data de uma imagem da galeria. */
export function editarMuralImagem(inep, id, campos) {
  return apiClient.put(`${BASE(inep)}/imagens/${id}`, campos);
}

/** A ordem nova da galeria: a lista inteira dos ids. */
export function ordenarMuralGaleria(inep, ids) {
  return apiClient.put(`${BASE(inep)}/identidade/galeria/ordem`, { ids });
}
