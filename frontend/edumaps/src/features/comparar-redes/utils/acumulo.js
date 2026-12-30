// src/features/comparar-redes/utils/acumulo.js
// #1117 (rodada BP, BP-02): os textos do indício de acúmulo na folha do
// SIOPE. Em público (/api/redes/acumulo) só as contagens de cada rede; na
// conta da rede (/api/rede/acumulo), os nomes da própria rede (D-BP-1).
import { rotuloPorte } from "@/features/ranking-recorte/constants.js";

const MES = ["", "janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
export const nomeMes = (m) => MES[m] ?? "—";
const n = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR"));
const plural = (k, um, varios) => `${n(k)} ${k === 1 ? um : varios}`;
export const pctAcumulo = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2 })}%`);

/** As redes com algum indício (as outras não entram na tabela). */
export function redesComIndicio(r) {
  return (r?.redes ?? []).filter((x) => x.algum > 0);
}

/** A frase do alto da seção pública. */
export function textoResumoUf(r) {
  if (!r?.redes?.length) return `Nenhuma rede municipal de ${r?.uf ?? "a UF"} tem a folha do SIOPE${r?.porte ? " nesse porte" : ""} na base.`;
  const com = redesComIndicio(r).length;
  const base = `Em ${r.ano}, das ${plural(r.redes.length, "rede municipal", "redes municipais")} de ${r.uf} com a folha no SIOPE${r.porte ? ` (porte ${rotuloPorte(r.porte)})` : ""}, `;
  if (!com) return base + "nenhuma tem profissional com indício de acúmulo.";
  return base + `${plural(com, "tem", "têm")} ao menos um profissional com indício de acúmulo: ${plural(r.totais.acima_60, "profissional", "profissionais")} com a carga somada acima de ${r.limite_horas} h e ${n(r.totais.outro_municipio)} na folha de outro município, contados rede a rede.`;
}

/** A tabela pública (a mesma do CSV). */
export function tabelaAcumuloUf(r) {
  const cabecalho = ["Município", "Código IBGE", "Porte", "Ano", "Mês", "Profissionais na folha", `Carga somada acima de ${r?.limite_horas ?? 60} h`, "Acima de 80 h", "Na folha de outro município", "Com algum indício", "Parte com algum indício (%)", "Método"];
  const linhas = redesComIndicio(r).map((x) => [x.municipio, x.codigo_ibge, rotuloPorte(x.porte), r.ano, nomeMes(x.mes), x.pessoas, x.acima_60, x.acima_80, x.outro_municipio, x.algum, x.pct_algum, r.metodo]);
  return { cabecalho, linhas };
}
export const nomeCsvAcumulo = (r) => `indicio-acumulo-${(r?.uf ?? "uf").toLowerCase()}-${r?.ano ?? ""}${r?.porte ? `-${r.porte}` : ""}.csv`;

/** A frase-resposta da página da rede (uma rede do vínculo). */
export function respostaRedeAcumulo(rede, limite = 60, ano = null) {
  if (rede.mes == null) return { frase: `A folha de ${rede.municipio} não está na base${ano ? ` em ${ano}` : ""}.`, itens: [] };
  const quando = `Em ${nomeMes(rede.mes)} de ${ano}`;
  if (!rede.algum) return { frase: `${quando}, nenhum dos ${n(rede.pessoas_folha)} profissionais da folha de ${rede.municipio} tem indício de acúmulo.`, itens: [] };
  const itens = [];
  if (rede.acima_60) itens.push({ texto: `${plural(rede.acima_60, "com", "com")} a carga somada acima de ${limite} h${rede.acima_80 ? ` (${n(rede.acima_80)} acima de 80 h)` : ""}`, nivel: "acao" });
  if (rede.outro_municipio) itens.push({ texto: `${plural(rede.outro_municipio, "na", "na")} folha de outro município`, nivel: "acao" });
  return { frase: `${quando}, ${n(rede.algum)} dos ${n(rede.pessoas_folha)} profissionais da folha de ${rede.municipio} ${rede.algum === 1 ? "tem" : "têm"} indício de acúmulo, para conferir:`, itens };
}

/** As marcas de uma pessoa, em texto (a cor nunca é a única pista). */
export function marcasPessoa(p, limite = 60) {
  const m = [];
  if (p.acima_60) m.push(`acima de ${limite} h`);
  if (p.outro_municipio) m.push("em outro município");
  return m.join(" e ");
}

/** Onde mais a pessoa está: as escolas da rede e os outros municípios. */
export function ondePessoa(p) {
  const e = p.escolas_rede ? `${plural(p.escolas_rede, "escola", "escolas")} da rede` : "no total da Secretaria, sem escola";
  return p.outros?.length ? `${e}; também em ${p.outros.join(", ")}` : e;
}
