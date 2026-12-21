// src/features/pedidos/utils/pedidos.js
//
// #1031 (rodada OP, OP-05): os pedidos da rede à escola. Funções puras sobre
// /api/gestor/:inep/pedidos e /api/rede/pedidos.

/** A situação de uma escola num pedido, em palavras (a cor nunca é a única pista). */
export const ROTULO_SITUACAO = {
  pendente: "Aguardando resposta",
  atrasado: "Atrasado",
  respondido: "Respondido",
  respondido_com_atraso: "Respondido com atraso",
};

const n = (q, um, varios) => `${q} ${q === 1 ? um : varios}`;

/** "05/03" (AAAA-MM-DD sem fuso). */
export function dataCurta(d) {
  if (!d) return "";
  const [, m, dia] = d.slice(0, 10).split("-");
  return `${dia}/${m}`;
}

/** "05/03/2094" */
export function dataBr(d) {
  if (!d) return "";
  const [a, m, dia] = d.slice(0, 10).split("-");
  return `${dia}/${m}/${a}`;
}

/** Quando vence, em palavras, para o pedido pendente. */
export function quandoVence(p) {
  if (p.situacao === "atrasado") return `venceu em ${dataCurta(p.prazo)}`;
  if (p.dias === 0) return "vence hoje";
  if (p.dias === 1) return "vence amanhã";
  return `vence em ${dataCurta(p.prazo)} (${p.dias} dias)`;
}

/** A frase-resposta da escola. */
export function respostaEscola(dados) {
  if (!dados.confirmada) {
    const a = dados.abertos ?? 0;
    return {
      frase: a ? `A rede tem ${n(a, "pedido aberto", "pedidos abertos")} para a escola.` : "A rede não pediu nada à escola.",
      itens: a
        ? [{ texto: "os pedidos aparecem depois que a secretaria confirmar esta conta; peça a confirmação à secretaria", nivel: "acao" }]
        : [],
    };
  }
  const abertos = dados.pedidos.filter((p) => p.situacao === "pendente" || p.situacao === "atrasado");
  if (!abertos.length) {
    return { frase: "Nada a responder à rede agora.", itens: dados.pedidos.length ? [{ texto: "os pedidos respondidos estão abaixo", nivel: "emdia" }] : [] };
  }
  return {
    frase: `A rede pediu ${n(abertos.length, "coisa", "coisas")} à escola:`,
    itens: abertos.map((p) => ({
      texto: `${p.titulo}: ${quandoVence(p)}`,
      nivel: "acao",
      acao: { rotulo: "Responder", href: `#pedido-${p.id}` },
    })),
  };
}

/** A frase-resposta da rede. */
export function respostaRede(dados) {
  const r = dados.resumo;
  if (!dados.pedidos.length) return { frase: "A rede ainda não fez pedidos às escolas.", itens: [] };
  if (!r.abertos) return { frase: "Todas as escolas responderam os pedidos da rede.", itens: [] };
  const itens = [];
  if (r.atrasadas) itens.push({ texto: `${n(r.atrasadas, "escola está atrasada", "escolas estão atrasadas")} em ao menos um pedido`, nivel: "acao" });
  return {
    frase: `${n(r.abertos, "pedido aberto", "pedidos abertos")}; ${n(r.escolas_sem_resposta, "escola ainda não respondeu", "escolas ainda não responderam")}.`,
    itens,
  };
}
