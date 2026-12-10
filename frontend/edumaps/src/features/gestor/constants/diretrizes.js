// src/features/gestor/constants/diretrizes.js — #840: os estados da consulta às normas.

export const ESTADO_DIRETRIZ = {
  ha_base: { rotulo: "Há base nas normas", classe: "bg-emerald-50 text-emerald-800 border-emerald-200" },
  ha_vedacao: { rotulo: "A norma veda", classe: "bg-red-50 text-red-800 border-red-200" },
  nao_encontrei: { rotulo: "Não encontrei base clara", classe: "bg-gray-50 text-gray-700 border-gray-200" },
};

/** O exercício da ação: o ano do prazo, senão o do início, senão o ano corrente. */
export function exercicioDaAcao({ prazo, inicio } = {}, hoje = new Date()) {
  const data = prazo || inicio;
  return data ? Number(String(data).slice(0, 4)) : hoje.getFullYear();
}

/** A linha curta da última consulta, na lista de ações do plano. */
export function resumoDiretriz(d) {
  if (!d) return null;
  const base = ESTADO_DIRETRIZ[d.estado]?.rotulo ?? d.estado;
  const decisao = d.decisao === "seguir_apesar" ? " · segue apesar da vedação" : d.decisao === "confirmada" ? " · confirmada"
    : d.estado === "ha_vedacao" ? " · sem decisão" : "";
  return `Normas: ${base}${decisao}`;
}
