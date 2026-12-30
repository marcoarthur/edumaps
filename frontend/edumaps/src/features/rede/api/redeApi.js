// src/features/rede/api/redeApi.js
//
// Espelha EduMaps::Plugin::API::Rede (#394). Convite: anônimo. Demais: sessão
// com papel `rede`; as escolas vêm dos vínculos ativos da conta.
import { apiClient } from "@/shared/api/client.js";
import { salvarDownload } from "@/shared/api/salvarDownload.js";   // os CSV salvam o arquivo

const BASE = "/api/rede";

/** @returns {Promise<{situacao: "valido"|"usado"|"vencido"|"substituido", nome: string, email: string}>} */
export function getConviteRede(token) {
  return apiClient.get(`${BASE}/convite/${token}`);
}

export function aceitarConviteRede(token, senha) {
  return apiClient.post(`${BASE}/convite/${token}`, { senha });
}

/** Conta e vínculos ativos. */
export function getRedeMe() {
  return apiClient.get(`${BASE}/me`);
}

/** @returns {Promise<{escolas: Array}>} escolas em atividade das redes da conta */
export function getRedeEscolas() {
  return apiClient.get(`${BASE}/escolas`);
}

/** Painel da rede (#396): por escola, o plano vigente e o andamento; e os totais. */
export function getRedePainel() {
  return apiClient.get(`${BASE}/painel`);
}

/** Planos não arquivados de uma escola da rede. */
export function getRedeEscolaPlanos(inep) {
  return apiClient.get(`${BASE}/escolas/${inep}/planos`);
}

/** Relatório de acompanhamento do plano, só leitura (o mesmo que a escola imprime). */
export function getRedeRelatorio(inep, planoId, exercicio = null) {
  return apiClient.get(`${BASE}/escolas/${inep}/planos/${planoId}/relatorio${exercicio ? `?exercicio=${exercicio}` : ""}`);
}

/** Metas comparáveis por indicador oficial (#397). */
/** #697: o IDEB das escolas da rede contra o esperado pelo contexto (só a rede). */
/** #992: a gestão no Censo, só o agregado de cada rede vinculada. { ano, aviso, redes: [{ nome, rede, uf, itens, acesso? }] } */
export function getRedeGestaoCenso() {
  return apiClient.get(`${BASE}/gestao-censo`);
}

export function getRedeIdebEsperado() {
  return apiClient.get(`${BASE}/ideb-esperado`);
}

export function getRedeIndicadores() {
  return apiClient.get(`${BASE}/indicadores`);
}

/** Custo por fonte de recurso na rede (#398): consolidado, por escola e encerrados à parte. */
export function getRedeCustos(exercicio = null) {
  return apiClient.get(`${BASE}/custos${exercicio ? `?exercicio=${exercicio}` : ""}`);
}

/** #717: os prazos do PDDE (execução e prestação de contas da UEx) por rede vinculada. */
export function getRedePddePrazos(ano) {
  return apiClient.get(`${BASE}/pdde/prazos`, { ano });
}

export function putRedePddePrazos(body) {
  return apiClient.put(`${BASE}/pdde/prazos`, body);
}

/** #717: a situação da prestação de contas das escolas da rede. */
export function getRedePddeAdimplencia(ano) {
  return apiClient.get(`${BASE}/pdde/adimplencia`, { ano });
}

/** #718: por escola, as necessidades abertas e o recurso (sem nota composta). */
export function getRedeManutencao(ano) {
  return apiClient.get(`${BASE}/manutencao`, { ano });
}

/** #719: o dinheiro da rede (totais, escolas com indicadores e alertas, UEx não ligadas). */
export function getRedeDinheiro(filtros = {}) {
  return apiClient.get(`${BASE}/dinheiro`, filtros);
}

/** #719: o CSV da lista de escolas, com os mesmos filtros. */
export function baixarRedeDinheiroCsv(filtros = {}) {
  return apiClient.download(`${BASE}/dinheiro.csv`, filtros).then(salvarDownload);
}

/** #720: a execução orçamentária da educação por subfunção, de cada ente da rede. */
export function getRedeExecucao(ano) {
  return apiClient.get(`${BASE}/dinheiro/execucao`, ano ? { ano_execucao: ano } : {});
}

/** #720: o CSV da execução, do exercício mostrado. */
export function baixarRedeExecucaoCsv(ano) {
  return apiClient.download(`${BASE}/dinheiro/execucao.csv`, ano ? { ano_execucao: ano } : {}).then(salvarDownload);
}

/** #780 (DS-03): a evolução das matrículas da rede e as escolas que mais ganharam e perderam. */
export function getRedeMatriculas() {
  return apiClient.get(`${BASE}/matriculas`);
}

/** #842: as ações PDDE das escolas com vedação apontada ou sem base, por escola e programa. */
export function getRedeDiretrizes(ano) {
  return apiClient.get(`${BASE}/diretrizes`, { ano });
}

/** #842: o CSV das ações sinalizadas. */
export function baixarRedeDiretrizesCsv(ano) {
  return apiClient.download(`${BASE}/diretrizes.csv`, { ano }).then(salvarDownload);
}

/** #859: os apontes do assessor nas escolas da rede, com o desfecho da escola. */
export function getRedeAssessor() {
  return apiClient.get(`${BASE}/assessor`);
}

/** #859: o CSV dos apontes. */
export function baixarRedeAssessorCsv() {
  return apiClient.download(`${BASE}/assessor.csv`).then(salvarDownload);
}

/** #869: as janelas de adesão aos programas do PDDE (as da rede e as nacionais). */
// #894: a que políticas a rede deveria aderir e a adesão informada
export function getRedePoliticas() {
  return apiClient.get(`${BASE}/politicas`);
}

export function putRedePolitica(body) {
  return apiClient.put(`${BASE}/politicas`, body);
}

export function getRedeAdesoes() {
  return apiClient.get(`${BASE}/adesoes`);
}

export function postRedeAdesao(body) {
  return apiClient.post(`${BASE}/adesoes`, body);
}

export function deleteRedeAdesao(id) {
  return apiClient.delete(`${BASE}/adesoes/${id}`);
}

/** #993: a trilha de formação em gestão (as da rede, editáveis; as da UF e as nacionais, só para ver). */
export function getRedeFormacoes() {
  return apiClient.get(`${BASE}/formacoes`);
}

export function postRedeFormacao(body) {
  return apiClient.post(`${BASE}/formacoes`, body);
}

export function putRedeFormacao(id, body) {
  return apiClient.put(`${BASE}/formacoes/${id}`, body);
}

// #1003 (GM-06): a rede indica (ou não) uma oferta nacional ou da UF às suas escolas.
export function putRedeFormacaoIndicacao(id, body) {
  return apiClient.put(`${BASE}/formacoes/${id}/indicacao`, body);
}

export function deleteRedeFormacao(id) {
  return apiClient.delete(`${BASE}/formacoes/${id}`);
}

// #899 (PL-03): "atualizar agora" — a leitura do assessor em segundo plano.
export function postRedeAssessorAtualizar() {
  return apiClient.post(`${BASE}/assessor/atualizar`, {});
}

// #897, #898: as contas de gestor das escolas da rede.
export function getRedeContasEscolas() {
  return apiClient.get(`${BASE}/contas-escolas`);
}

export function putRedeContaEscola(id, situacao) {
  return apiClient.put(`${BASE}/contas-escolas/${id}`, { situacao });
}

export function postRedeContaEscolaConvite(id) {
  return apiClient.post(`${BASE}/contas-escolas/${id}/convite`, {});
}

export function postRedeEscolaConvite(codInep, body) {
  return apiClient.post(`${BASE}/escolas/${codInep}/convite`, body);
}

/** #1042 (OE-01): o convite das escolas em lote, por e-mail. A prévia diz, por linha, o que convida. */
export function postRedeConvitesPrevia(texto) {
  return apiClient.post(`${BASE}/escolas/convites/previa`, { texto });
}

export function postRedeConvites(texto) {
  return apiClient.post(`${BASE}/escolas/convites`, { texto });
}

/** #1048 (CV-01): reenvia por e-mail o convite de todas as convidadas com o link vencido. */
export function postRedeReenviarConvitesVencidos() {
  return apiClient.post(`${BASE}/contas-escolas/convites-vencidos/reenviar`, {});
}

export function postRedeContaEscolaConviteEmail(id) {
  return apiClient.post(`${BASE}/contas-escolas/${id}/convite-email`, {});
}

/** #961 (MP-05): o Mural das escolas da rede (o painel, o estado e a próxima eleição). */
export function getRedeMural() {
  return apiClient.get(`${BASE}/mural`);
}

/** #961: o feed do território (as entradas publicadas das escolas da rede). */
// #1004 (GM-03): os pedidos de retirada do ano, em totais da rede
export function getRedeMuralRetiradas(ano) {
  return apiClient.get(`${BASE}/mural/retiradas`, ano ? { ano } : undefined);
}

export function getRedeMuralFeed(pagina = 1) {
  return apiClient.get(`${BASE}/mural/feed`, { pagina });
}

/** #961: suspende o Mural de uma escola (cod_inep) ou da rede inteira (sem cod_inep). */
export function suspenderRedeMural(body) {
  return apiClient.post(`${BASE}/mural/suspender`, body);
}

export function retomarRedeMural(body) {
  return apiClient.post(`${BASE}/mural/retomar`, body);
}

/** #961: liga o modo período eleitoral ({tp_dependencia, co_municipio, inicio, fim}). */
export function putRedeMuralPeriodo(body) {
  return apiClient.put(`${BASE}/mural/periodo`, body);
}

export function cancelarRedeMuralPeriodo(body) {
  return apiClient.delete(`${BASE}/mural/periodo`, body);
}

/** #980 (PZ-05): as redes sociais que as escolas podem ligar no Mural. Devolve o painel. */
export function putRedeMuralRedesSociais(body) {
  return apiClient.put(`${BASE}/mural/redes-sociais`, body);
}

/** #981 (PZ-05): se as escolas da rede podem ter a galeria no Mural. Corpo: { tp_dependencia, co_municipio, permitida }. */
export function putRedeMuralGaleria(body) {
  return apiClient.put(`${BASE}/mural/galeria`, body);
}

/** #980 (PZ-02): a rede retira uma imagem (com o motivo) ou repõe. Corpo: { tp_dependencia, co_municipio, cod_inep, motivo? }. */
export function retirarRedeMuralImagem(id, body) {
  return apiClient.post(`${BASE}/mural/imagens/${id}/retirar`, body);
}

export function reporRedeMuralImagem(id, body) {
  return apiClient.post(`${BASE}/mural/imagens/${id}/repor`, body);
}

/** #985 (PE-03): as imagens de uma escola da rede, sob demanda: { cod_inep, imagens }. */
export function getRedeMuralEscolaImagens(inep) {
  return apiClient.get(`${BASE}/mural/escolas/${inep}/imagens`);
}

/** O arquivo da imagem com a sessão (a rede vê inclusive a retirada): { blob }. */
export function baixarRedeMuralImagem(id) {
  return apiClient.download(`${BASE}/mural/imagens/${id}`);
}

/** #1029: o calendário da rede: os prazos dela e as ações das escolas por dia. */
export function getRedeCalendario({ de, ate } = {}) {
  return apiClient.get(`${BASE}/calendario`, { ...(de ? { de } : {}), ...(ate ? { ate } : {}) });
}

/** #1029: baixa o .ics da rede para a agenda. */
export function baixarRedeCalendarioIcs() {
  return apiClient.download(`${BASE}/calendario/ics`).then(salvarDownload);
}

/** #1030: as escolas da rede com mudança forte no Censo (só o que o INEP publicou). */
export function getRedeConferenciaCenso() {
  return apiClient.get("/api/rede/censo");
}

// #1031: os pedidos da rede às escolas.
/** { hoje, resumo, pedidos } */
/** #1033: a autoavaliação das escolas (o agregado e os encaminhados) */
export function getRedeAutoavaliacao(ano) {
  return apiClient.get(`/api/rede/autoavaliacao${ano ? `?ano=${ano}` : ""}`);
}

/** #1043 (OE-02): a autoavaliação no documento do conselho: só os totais do ano. */
export function getRedeAutoavaliacaoConselho(ano) {
  return apiClient.get("/api/rede/autoavaliacao/conselho", ano ? { ano } : {});
}

export function getRedePedidos() {
  return apiClient.get("/api/rede/pedidos");
}

/** { titulo, motivo, espera, prazo, escolas: "todas" | [inep], tp_dependencia?, co_municipio? } → { id } */
export function criarRedePedido(p) {
  return apiClient.post("/api/rede/pedidos", p);
}

export function mudarPrazoRedePedido(id, prazo) {
  return apiClient.put(`/api/rede/pedidos/${id}/prazo`, { prazo });
}

export function cancelarRedePedido(id) {
  return apiClient.post(`/api/rede/pedidos/${id}/cancelar`, {});
}

/** O documento que a escola anexou à resposta. */
export function baixarDocumentoPedido(id, inep) {
  return apiClient.download(`/api/rede/pedidos/${id}/escolas/${inep}/documento`).then(salvarDownload);
}

/** Os totais do ano para o conselho (sem títulos nem textos). */
export function getRedePedidosConselho(ano) {
  return apiClient.get("/api/rede/pedidos/conselho", ano ? { ano } : {});
}

// #1032 (fase 2): o WhatsApp da rede. `rede` = { tp_dependencia, co_municipio }
// quando a conta tem mais de uma rede.
const redeQuery = (rede) => (rede ? { tp_dependencia: rede.tp_dependencia, co_municipio: rede.co_municipio } : {});

/** A conta (sem o token), os modelos e o gasto; ou { escolha: [redes] }. */
export function getRedeWhatsapp(rede) {
  return apiClient.get("/api/rede/whatsapp", redeQuery(rede));
}

/** { waba_id, phone_number_id, token?, app_secret?, modelos?: { tipo: { nome, idioma } } } */
export function salvarRedeWhatsapp(dados, rede) {
  return apiClient.put("/api/rede/whatsapp", { ...dados, ...redeQuery(rede) });
}

export function testarRedeWhatsapp(rede) {
  return apiClient.post("/api/rede/whatsapp/testar", redeQuery(rede));
}

export function ligarRedeWhatsapp(ligado, rede) {
  return apiClient.post("/api/rede/whatsapp/ligar", { ligado, ...redeQuery(rede) });
}

export function removerRedeWhatsapp(rede) {
  const q = new URLSearchParams(redeQuery(rede)).toString();
  return apiClient.delete(`/api/rede/whatsapp${q ? `?${q}` : ""}`);
}

/** #1117 (BP-02): as pessoas com indício de acúmulo na folha das redes do vínculo (sem CPF). */
export function getRedeAcumulo(ano = null) {
  return apiClient.get(`/api/rede/acumulo${ano ? `?ano=${ano}` : ""}`);
}

/** #1116 (BP-01): a equipe das escolas da rede pela folha; `nome` busca dentro da rede (3 letras ou mais). */
export function getRedeEquipe({ ano = null, nome = null } = {}) {
  const q = new URLSearchParams();
  if (ano) q.set("ano", String(ano));
  if (nome) q.set("nome", nome);
  const s = q.toString();
  return apiClient.get(`/api/rede/equipe${s ? `?${s}` : ""}`);
}
