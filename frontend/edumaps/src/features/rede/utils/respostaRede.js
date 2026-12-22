// src/features/rede/utils/respostaRede.js
//
// #1011: a frase-resposta do painel da rede ("quais escolas pedem atenção"),
// montada no frontend com o que o painel já lê: os planos das escolas, as
// contas a confirmar e a fila do Mural. Função pura, para o teste cobrir as
// combinações.

const n = (q, um, varios) => `${q} ${q === 1 ? um : varios}`;

/**
 * @param {{ escolas?: object[], totais?: { sem_plano_vigente?: number, acoes_atrasadas?: number } }|null} painel
 * @param {{ totais?: { a_confirmar?: number } }|null} contas
 * @param {{ fila?: object[] }|null} mural
 * @param {{ filtrar?: (f: string) => void }} [acoes]
 */
export function respostaRede(painel, contas, mural, acoes = {}) {
  const itens = [];
  const semPlano = painel?.totais?.sem_plano_vigente ?? 0;
  if (semPlano) {
    itens.push({
      texto: `${n(semPlano, "escola está", "escolas estão")} sem plano de gestão vigente`,
      nivel: "acao",
      acao: { rotulo: "Ver quais", onclick: () => acoes.filtrar?.("sem_plano") },
    });
  }
  const comAtraso = (painel?.escolas ?? []).filter((e) => (e.plano?.n_atrasadas ?? 0) > 0).length;
  if (comAtraso) {
    const acoesAtrasadas = painel?.totais?.acoes_atrasadas ?? 0;
    itens.push({
      texto: `${n(comAtraso, "escola tem", "escolas têm")} ações atrasadas no plano (${n(acoesAtrasadas, "ação", "ações")})`,
      nivel: "acao",
      acao: { rotulo: "Ver quais", onclick: () => acoes.filtrar?.("atrasadas") },
    });
  }
  const aConfirmar = contas?.totais?.a_confirmar ?? 0;
  if (aConfirmar) {
    itens.push({
      texto: `${n(aConfirmar, "conta de escola espera", "contas de escola esperam")} a confirmação da secretaria`,
      nivel: "acao",
      acao: { rotulo: "Confirmar", href: "/rede/escolas" },
    });
  }
  // #1054 (AR-01): os convites que venceram sem uso; o reenvio em lote fica
  // na página das escolas (#1048)
  const vencidos = contas?.totais?.convites_vencidos ?? 0;
  if (vencidos) {
    itens.push({
      texto: `${n(vencidos, "convite de escola venceu", "convites de escola venceram")} sem uso`,
      nivel: "acao",
      acao: { rotulo: "Reenviar", href: "/rede/escolas" },
    });
  }
  const fila = mural?.fila?.length ?? 0;
  if (fila) {
    itens.push({
      texto: `${n(fila, "foto do Mural está", "fotos do Mural estão")} fora do ar ou com pedido de retirada`,
      nivel: "acao",
      acao: { rotulo: "Ver a fila", href: "/rede/mural" },
    });
  }
  const frase = itens.length
    ? `A rede tem ${n(itens.length, "coisa", "coisas")} para acompanhar:`
    : "Nada pede ação na rede agora.";
  return { frase, itens };
}
