// src/features/comparar-redes/utils/efetivos.js
// #1121 (rodada EQ, EQ-01): os efetivos da folha de cada rede pela estratégia
// 18.1 do PNE (90% do magistério e 50% dos não docentes em cargo efetivo).
// Referência, não veredito (D-EQ-2): os textos dizem "efetivos na folha
// declarada" e põem a meta ao lado, sem "cumpre" nem "descumpre".
import { rotuloPorte } from "@/features/ranking-recorte/constants.js";

const n = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR"));
const plural = (k, um, varios) => `${n(k)} ${k === 1 ? um : varios}`;
export const pctEfetivo = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);

/** A frase do alto da seção pública. */
export function textoResumoEfetivos(r) {
  if (!r?.redes?.length) return `Nenhuma rede municipal de ${r?.uf ?? "a UF"} tem a folha do SIOPE${r?.porte ? " nesse porte" : ""} na base.`;
  const legiveis = r.redes.length - (r.redes_vinculo_incerto ?? 0);
  let s = `Em ${r.ano}, ${plural(r.redes_meta_magisterio, "rede", "redes")} de ${legiveis} ${r.redes_meta_magisterio === 1 ? "tem" : "têm"} `
    + `${r.meta_pct_magisterio}% ou mais do magistério efetivo na folha declarada ao SIOPE, a referência do PNE; `
    + `no conjunto, ${pctEfetivo(r.totais.pct_magisterio)}. Nos não docentes, ${plural(r.redes_meta_nao_docentes, "rede chega", "redes chegam")} a ${r.meta_pct_nao_docentes}%.`;
  if (r.redes_vinculo_incerto) s += ` ${plural(r.redes_vinculo_incerto, "rede declarou", "redes declararam")} a maior parte da folha sem vínculo e ${r.redes_vinculo_incerto === 1 ? "fica" : "ficam"} de fora.`;
  return s;
}

/** A tabela pública (a mesma do CSV). */
export function tabelaEfetivos(r) {
  const cabecalho = ["Município", "Código IBGE", "Porte", "Ano", "Mês", "Magistério", "Magistério efetivo", "Magistério efetivo (%)",
    "Não docentes", "Não docentes efetivos", "Não docentes efetivos (%)", "Sem vínculo efetivo nem temporário (%)", "Vínculo legível", "Método"];
  const linhas = (r?.redes ?? []).map((x) => [x.municipio, x.codigo_ibge, rotuloPorte(x.porte), r.ano, x.mes_nome, x.magisterio, x.magisterio_efetivos,
    x.pct_magisterio, x.nao_docentes, x.nao_docentes_efetivos, x.pct_nao_docentes, x.pct_sem_vinculo, x.vinculo_incerto ? "não" : "sim", r.metodo]);
  return { cabecalho, linhas };
}

export const nomeCsvEfetivos = (r) => `efetivos-pne-${(r?.uf ?? "uf").toLowerCase()}-${r?.ano ?? ""}${r?.porte ? `-${r.porte}` : ""}.csv`;

/** O item da frase-resposta na conta da rede (a equipe das escolas). */
export function itemEfetivosRede(e) {
  if (!e) return null;
  if (e.vinculo_incerto) return { texto: `A rede declarou ${pctEfetivo(e.pct_sem_vinculo)} da folha sem vínculo efetivo nem temporário: a parte de efetivos não dá para ler.`, nivel: "acao" };
  return {
    texto: `${pctEfetivo(e.pct_magisterio)} do magistério é efetivo na folha (a referência do PNE é ${e.meta_pct_magisterio}%); nos não docentes, ${pctEfetivo(e.pct_nao_docentes)} (referência de ${e.meta_pct_nao_docentes}%).`,
    nivel: "info",
  };
}
