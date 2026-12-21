// src/features/gestor/utils/respostaPainel.js
//
// #1010: a frase-resposta do painel do gestor ("o que a escola precisa
// fazer agora"), montada no frontend com o que o painel já lê: o assessor
// e o Mural. Função pura, para o teste cobrir as combinações.

const n = (q, um, varios) => `${q} ${q === 1 ? um : varios}`;

/**
 * @param {{ apontes?: number, naoConfirmada?: string|null }|null} assessor
 * @param {{ imagens_pendentes?: { fora_do_ar?: number, na_fila?: number },
 *           contestacoes_pendentes?: number, fora_do_ar?: { texto?: string }|null }|null} mural
 * @param {{ verApontes?: () => void }} [acoes]
 * @param {{ confirmada?: number, abertos?: number, pedidos?: Array<{situacao: string}> }|null} [pedidos] #1031
 * @returns {{ frase: string, itens: object[] }}
 */
export function respostaPainel(assessor, mural, acoes = {}, pedidos = null) {
  const itens = [];
  // #1031: os pedidos da rede; a conta não confirmada já tem o aviso acima
  const abertos = pedidos?.confirmada ? pedidos.pedidos.filter((p) => p.situacao === "pendente" || p.situacao === "atrasado") : [];
  if (abertos.length) {
    const atrasados = abertos.filter((p) => p.situacao === "atrasado").length;
    itens.push({
      texto: `a rede tem ${n(abertos.length, "pedido", "pedidos")} para a escola responder${atrasados ? ` (${n(atrasados, "atrasado", "atrasados")})` : ""}`,
      nivel: "acao",
      acao: { rotulo: "Responder", href: "/gestor/pedidos" },
    });
  }
  if (assessor?.naoConfirmada) {
    itens.push({
      texto:
        "a secretaria ainda não confirmou esta conta; até lá, os apontes do assessor e o IDEB esperado da escola não aparecem",
      nivel: "acao",
    });
  }
  if (assessor?.apontes) {
    itens.push({
      texto: `o assessor tem ${n(assessor.apontes, "aponte", "apontes")} sobre os dados da escola`,
      nivel: "acao",
      acao: { rotulo: "Ver os apontes", onclick: acoes.verApontes },
    });
  }
  const img = mural?.imagens_pendentes ?? {};
  if (img.fora_do_ar) {
    itens.push({
      texto: `${n(img.fora_do_ar, "foto do Mural está fora do ar", "fotos do Mural estão fora do ar")} por pedido de retirada ou pela secretaria`,
      nivel: "acao",
      acao: { rotulo: "Revisar", href: "/gestor/mural" },
    });
  }
  if (img.na_fila) {
    itens.push({
      texto: `${n(img.na_fila, "foto já revisada recebeu", "fotos já revisadas receberam")} um pedido novo de retirada`,
      nivel: "acao",
      acao: { rotulo: "Ver o pedido", href: "/gestor/mural" },
    });
  }
  if (mural?.contestacoes_pendentes) {
    itens.push({
      texto: `${n(mural.contestacoes_pendentes, "contestação de parceria espera", "contestações de parceria esperam")} a resposta da escola`,
      nivel: "acao",
      acao: { rotulo: "Responder", href: "/gestor/mural" },
    });
  }
  if (mural?.fora_do_ar?.texto) {
    itens.push({ texto: `o Mural da escola está fora do ar: ${mural.fora_do_ar.texto}`, nivel: "info" });
  }

  const pendencias = itens.filter((i) => i.nivel === "acao").length;
  const frase = pendencias
    ? `A escola tem ${n(pendencias, "coisa", "coisas")} para resolver:`
    : "Nada pede ação agora.";
  return { frase, itens };
}
