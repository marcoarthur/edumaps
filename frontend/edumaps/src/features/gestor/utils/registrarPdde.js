// src/features/gestor/utils/registrarPdde.js
//
// #759 (DE-02): o caminho de "O dinheiro da escola" para registrar a ação
// paga com o PDDE: o plano vigente mais recente, com o formulário de ação
// já aberto e a fonte PDDE escolhida (?nova_acao=pdde). Sem plano vigente,
// a lista de planos, onde a escola cria o plano.

export function urlRegistrarPdde(planoId) {
  return planoId ? `/gestor/planos/${planoId}?nova_acao=pdde` : "/gestor/planos";
}

export function urlPlano(planoId) {
  return planoId ? `/gestor/planos/${planoId}` : "/gestor/planos";
}

export const TEXTO_SEM_PLANO = "A escola ainda não tem um plano de gestão vigente: crie o plano e registre nele as ações pagas com o PDDE.";
