// src/features/contexto-ideb/utils/idebDecomposto.js
// #880–#882: formatação e tabelas do IDEB decomposto (N × P).

export const num = (v, casas = 2) =>
  v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: casas, maximumFractionDigits: casas });

export const CASOS = [
  { id: "fluxo", rotulo: "o fluxo pesa", cor: "bg-amber-100 text-amber-900" },
  { id: "os_dois", rotulo: "os dois pesam", cor: "bg-red-100 text-red-900" },
  { id: "aprendizado", rotulo: "o aprendizado pesa", cor: "bg-sky-100 text-sky-900" },
];
export const rotuloCaso = (id) => CASOS.find((c) => c.id === id)?.rotulo ?? id;

/** O CSV das escolas da rede por caso (#880). */
export function tabelaEscolasRede(d) {
  return {
    cabecalho: ["inep", "escola", "ano", "nota_padronizada_n", "rendimento_p", "ideb", "fluxo_tira", "caso", "versao"],
    linhas: (d?.escolas ?? []).map((e) => [e.id_escola, e.nome, d.ano, e.n, e.p, e.ideb, Number(e.perda_fluxo.toFixed(2)), e.caso, d.versao]),
  };
}

/** O CSV das redes pelo quanto o fluxo tira (#882). */
export function tabelaRedes(d) {
  return {
    cabecalho: ["codigo_ibge", "municipio", "uf", "ano", "escolas", "fluxo_tira_mediana", "nota_padronizada_mediana", "rendimento_mediano", "ideb_mediano", "escolas_fluxo_pesa", "versao"],
    linhas: (d?.redes ?? []).map((r) => [r.codigo_ibge, r.municipio, r.uf, d.ano, r.escolas, r.perda, r.n, r.p, r.ideb, r.escolas_fluxo, d.versao]),
  };
}

export const nomeCsvRedes = (d) => `ideb-fluxo-redes-${d.etapa}-${d.uf ?? "BR"}-${d.ano}-${d.versao}.csv`;
export const nomeCsvEscolasRede = (d, codigoIbge) => `ideb-decomposto-${codigoIbge}-${d.rede}-${d.etapa}-${d.ano}-${d.versao}.csv`;
