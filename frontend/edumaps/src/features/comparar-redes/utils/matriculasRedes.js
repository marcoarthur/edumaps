// #790 (DT-03): a evolução das matrículas das redes municipais da UF na
// comparação de redes: o filtro, a ordenação, a frase e o CSV do bloco.
import { variacaoCurta } from "@/shared/utils/matriculasRedes.js";

export const FILTROS = [
  { id: "todas", label: "Todas as redes" },
  { id: "perdeu", label: "Perderam alunos" },
  { id: "perdeu5", label: "Perderam mais de 5%" },
  { id: "perdeu10", label: "Perderam mais de 10%" },
  { id: "ganhou", label: "Ganharam alunos" },
  // #808 (DV-02): só na creche e na pré, com a geração carregada
  { id: "alem_geracao", label: "Perderam mais de 5 pontos além da geração", geracao: true },
  // #819 (DW-02): só onde há a geração futura (a pré; a creche está nascendo)
  { id: "perde_futura", label: "Vão perder 15% ou mais das crianças da idade", futura: true },
];
/** As etapas com a geração ao lado (#808). */
export const ETAPAS_GERACAO = ["creche", "pre_escola"];
export const ALEM_PP = 5;
/** O bloco mostra a geração nesta etapa? */
export const temGeracao = (m, etapa) => !!m?.nascidos && ETAPAS_GERACAO.includes(etapa);
/** #819: a etapa tem a geração futura (a soma da UF no resumo)? */
export const temFutura = (m, etapa) => temGeracao(m, etapa) && !!m?.resumo?.etapas?.[etapa]?.perde_futura;
/** Os filtros da etapa (o da geração só onde há geração; o do futuro, onde há futuro). */
export const filtrosDa = (m, etapa) => FILTROS.filter((f) => (!f.geracao || temGeracao(m, etapa)) && (!f.futura || temFutura(m, etapa)));
export const PERDE_FUTURA_PCT = 15;
export const MIN_ALUNOS = 1000;

/** A rede passa no filtro? (o % só vale com a variação em %, sem base pequena) */
export function passa(r, filtro, minAlunos = 0, pp = ALEM_PP, pctFutura = PERDE_FUTURA_PCT) {
  // #799: o mínimo olha o tamanho da rede (o total), qualquer que seja a etapa
  if (minAlunos && !((r.de_rede ?? r.de ?? r.ate ?? 0) >= minAlunos)) return false;
  const v = r.variacao;
  if (filtro === "todas") return true;
  if (filtro === "alem_geracao") return r.alem_geracao_pp != null && r.alem_geracao_pp < -pp;
  if (filtro === "perde_futura") return r.futura?.variacao?.pct != null && r.futura.variacao.pct <= -pctFutura;
  if (!v) return false;
  if (filtro === "perdeu") return v.n < 0;
  if (filtro === "ganhou") return v.n > 0;
  if (filtro === "perdeu5") return v.pct != null && v.pct < -5;
  if (filtro === "perdeu10") return v.pct != null && v.pct < -10;
  return true;
}

const VAL = {
  municipio: (r) => r.municipio ?? "",
  de: (r) => r.de, ate: (r) => r.ate,
  variacao: (r) => r.variacao?.pct ?? null,
  repasse_por_aluno: (r) => r.repasse_por_aluno, folha_por_aluno: (r) => r.folha_por_aluno,
  geracao: (r) => r.geracao?.variacao?.pct ?? null, alem_geracao_pp: (r) => r.alem_geracao_pp ?? null,   // #808
  futura: (r) => r.futura?.variacao?.pct ?? null,   // #819
};

/** Filtra e ordena; vazios sempre no fim. */
export function linhasMatriculas(redes, { filtro = "todas", minAlunos = 0, coluna = "variacao", sentido = "asc", pp = ALEM_PP, pctFutura = PERDE_FUTURA_PCT } = {}) {
  const v = VAL[coluna] ?? VAL.variacao;
  const s = sentido === "asc" ? 1 : -1;
  return (redes ?? []).filter((r) => passa(r, filtro, minAlunos, pp, pctFutura)).sort((a, b) => {
    const x = v(a), y = v(b);
    if (x == null && y == null) return (a.municipio ?? "").localeCompare(b.municipio ?? "", "pt-BR");
    if (x == null) return 1;
    if (y == null) return -1;
    if (typeof x === "string") return s * x.localeCompare(y, "pt-BR");
    return s * (x - y);
  });
}

/** "469 de 645 redes municipais perderam alunos de 2023 a 2025 e 175 ganharam; a soma das redes -2,4%." */
export function textoResumoMatriculas(m, etapa = "total") {
  const geral = m?.resumo;
  const ed = m?.edicoes ?? [];
  if (!geral || !ed.length) return "";
  const naEtapa = etapa && etapa !== "total";
  const r = naEtapa ? { redes: geral.redes, ...(geral.etapas?.[etapa] ?? { com_variacao: 0, perderam: 0, ganharam: 0 }) } : geral;
  const tot = r.total ? `; a soma das redes ${variacaoCurta(r.total)}` : "";
  const sem = r.redes - r.com_variacao;
  const perd = r.perderam === 1 ? "perdeu" : "perderam";
  const ganh = r.ganharam === 1 ? "ganhou" : "ganharam";
  const onde = naEtapa ? ` ${NA_ETAPA[etapa] ?? ""}` : "";
  return `${r.perderam} de ${r.redes} redes municipais ${perd} alunos${onde} de ${ed[0]} a ${ed[ed.length - 1]} e ${r.ganharam} ${ganh}${tot}.`
    + (sem ? ` ${sem} ${naEtapa ? "sem a etapa nas duas edições, sem a edição anterior ou que abriram a etapa" : "sem a edição anterior ou a atual"}.` : "");
}

// ---------------------------------------------------------------------------
// #799 (DU-03): as etapas no bloco. A rede numa etapa troca de, ate e a
// variação pelos da etapa; o tamanho da rede (o total) fica em de_rede, para
// o filtro de mil alunos, e a rede inteira em _rede, para o CSV.
export const NA_ETAPA = { creche: "na creche", pre_escola: "na pré-escola", anos_iniciais: "nos anos iniciais",
  anos_finais: "nos anos finais", medio: "no ensino médio" };
const ARTIGO = { creche: ["a creche", false], pre_escola: ["a pré-escola", false], anos_iniciais: ["os anos iniciais", true],
  anos_finais: ["os anos finais", true], medio: ["o ensino médio", false] };

/** As redes lidas numa etapa ("total" devolve as mesmas). */
export function redesNaEtapa(redes, etapa) {
  if (!etapa || etapa === "total") return redes ?? [];
  return (redes ?? []).map((r) => {
    const e = r.etapas?.[etapa] ?? {};
    return { ...r, de: e.de ?? null, ate: e.ate ?? null, variacao: e.variacao ?? null,
      variacao_motivo: e.variacao ? undefined : (e.variacao_motivo ?? "sem_etapa"), de_rede: r.de ?? r.ate ?? null, _rede: r,
      geracao: e.geracao ?? null, alem_geracao_pp: e.alem_geracao_pp ?? null,   // #808
      futura: e.geracao?.futura ?? null, futura_motivo: e.geracao?.futura_motivo ?? null };   // #819
  });
}

const pctTxt = (v) => (v.pct == null ? `${v.n > 0 ? "+" : "−"}${Math.abs(v.n).toLocaleString("pt-BR")} alunos`
  : `${v.pct > 0 ? "+" : v.pct < 0 ? "−" : ""}${Math.abs(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);
const lista = (xs) => (xs.length > 1 ? `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}` : xs[0] ?? "");

/**
 * A soma das redes da UF por etapa, destacando a que vai contra o total: "A
 * soma das redes caiu 2,4% de 2023 a 2025, mas os anos iniciais cresceram
 * 1,4% e o ensino médio 1,2%; caíram a pré-escola (−7,9%), a creche (−3,6%)
 * e os anos finais (−1,7%)."
 */
export function textoEtapasUf(m) {
  const r = m?.resumo;
  const v = r?.total;
  const ets = (m?.etapas ?? []).map((e) => ({ ...e, v: r?.etapas?.[e.etapa]?.total })).filter((e) => e.v && ARTIGO[e.etapa]);
  if (!v || !ets.length) return "";
  const caiu = v.n < 0 ? "caiu" : v.n > 0 ? "cresceu" : "ficou estável";
  const base = `A soma das redes ${caiu}${v.n ? ` ${pctTxt(v).replace(/^[+−]/, "")}` : ""} de ${v.de} a ${v.ate}`;
  const curto = (e) => `${ARTIGO[e.etapa][0]} (${pctTxt(e.v)})`;
  const sinal = Math.sign(v.n);
  const contra = sinal ? ets.filter((e) => Math.sign(e.v.n) === -sinal) : [];
  if (!contra.length) return `${base}. Por etapa: ${lista(ets.map(curto))}.`;
  const favor = ets.filter((e) => Math.sign(e.v.n) === sinal);
  const verboContra = (e, primeiro) => {
    const pl = ARTIGO[e.etapa][1];
    const vb = sinal < 0 ? (pl ? "cresceram" : "cresceu") : (pl ? "caíram" : "caiu");
    return primeiro ? `${ARTIGO[e.etapa][0]} ${vb} ${pctTxt(e.v).replace(/^[+−]/, "")}` : `${ARTIGO[e.etapa][0]} ${pctTxt(e.v).replace(/^[+−]/, "")}`;
  };
  const partes = contra.map((e, i) => verboContra(e, i === 0));
  const vbFavor = sinal < 0 ? (favor.length > 1 || ARTIGO[favor[0]?.etapa]?.[1] ? "caíram" : "caiu") : (favor.length > 1 || ARTIGO[favor[0]?.etapa]?.[1] ? "cresceram" : "cresceu");
  const resto = favor.length ? `; ${vbFavor} ${lista(favor.map(curto))}` : "";
  return `${base}, mas ${lista(partes)}${resto}.`;
}

/** O CSV do bloco, como está na tela. */
export function tabelaMatriculas(m, linhas, uf) {
  const ed = m?.edicoes ?? [];
  // #799: todas as etapas, qualquer que seja a da tela (a linha volta à rede inteira)
  const ets = (m?.etapas ?? []).map((e) => e.etapa);
  const gets = m?.nascidos ? ets.filter((e) => ETAPAS_GERACAO.includes(e)) : [];
  const fets = gets.filter((e) => temFutura(m, e));
  const cabecalho = ["uf", "codigo_ibge", "municipio", "porte", `matriculas_${ed[0] ?? ""}`, `matriculas_${ed[ed.length - 1] ?? ""}`,
    "variacao_alunos", "variacao_pct", "base_pequena", "sem_variacao", "repasse_federal_por_aluno", "folha_por_aluno",
    ...ets.flatMap((e) => [`${e}_${ed[0] ?? ""}`, `${e}_${ed[ed.length - 1] ?? ""}`, `${e}_variacao_alunos`, `${e}_variacao_pct`]),
    // #808: a geração (crianças da idade) e a diferença, na creche e na pré
    ...gets.flatMap((e) => [`${e}_criancas_idade_${ed[0] ?? ""}`, `${e}_criancas_idade_${ed[ed.length - 1] ?? ""}`, `${e}_criancas_idade_variacao_pct`, `${e}_alem_geracao_pp`]),
    // #819: a geração até a última edição já nascida (só onde há)
    ...fets.flatMap((e) => [`${e}_criancas_${m.resumo.etapas[e].perde_futura.ano}`, `${e}_criancas_futura_pct`])];
  const out = (linhas ?? []).map((x) => x._rede ?? x).map((r) => [uf, r.codigo_ibge, r.municipio, r.porte ?? "", r.de ?? "", r.ate ?? "",
    r.variacao?.n ?? "", r.variacao?.pct ?? "", r.variacao?.base_pequena ? "sim" : "não",
    r.variacao ? "" : variacaoCurta(null, r.variacao_motivo), r.repasse_por_aluno ?? "", r.folha_por_aluno ?? "",
    ...ets.flatMap((e) => { const x = r.etapas?.[e] ?? {}; return [x.de ?? "", x.ate ?? "", x.variacao?.n ?? "", x.variacao?.pct ?? ""]; }),
    ...gets.flatMap((e) => { const g = r.etapas?.[e]?.geracao ?? {}; return [g.de ?? "", g.ate ?? "", g.variacao?.pct ?? "", r.etapas?.[e]?.alem_geracao_pp ?? ""]; }),
    ...fets.flatMap((e) => { const f = r.etapas?.[e]?.geracao?.futura ?? {}; return [f.ate ?? "", f.variacao?.pct ?? ""]; })]);
  out.push([], [`Fonte: ${m?.fonte ?? "Censo Escolar (INEP)"}, edições ${ed.join(", ")}. A rede municipal de cada edição: a escola conta na rede e no município em que estava naquela edição. Sem a edição anterior, sem variação; com menos de ${m?.base_min ?? 30} alunos na primeira, só a diferença em alunos.`]);
  if (gets.length) out.push([`Crianças da idade: ${m.nascidos.fonte}, na coorte da idade em 31 de março de cada edição; vazias sem todas as UFs carregadas. "alem_geracao_pp" é a variação da rede menos a das crianças da idade, em pontos. ${m.nascidos.aviso}`]);
  return { cabecalho, linhas: out };
}

// #808 (DV-02): a geração ao lado das redes. "Na pré-escola, as redes
// municipais de SP perdem 7,9%, e as crianças da idade caíram 8,1%. 45 das
// 398 redes com mil alunos ou mais perdem mais de 5 pontos além da geração."
export function textoGeracaoUf(m, etapa, uf) {
  if (!temGeracao(m, etapa)) return "";
  const r = m?.resumo?.etapas?.[etapa];
  const v = r?.total, g = r?.geracao;
  if (!v || !g || v.pct == null || g.pct == null) return "";
  const num = (x) => Math.abs(x).toLocaleString("pt-BR", { maximumFractionDigits: 1 });
  const vr = v.n < 0 ? `perdem ${num(v.pct)}%` : v.n > 0 ? `ganham ${num(v.pct)}%` : "ficam estáveis";
  const vg = g.n < 0 ? `caíram ${num(g.pct)}%` : g.n > 0 ? `cresceram ${num(g.pct)}%` : "ficaram estáveis";
  const cap = NA_ETAPA[etapa][0].toUpperCase() + NA_ETAPA[etapa].slice(1);
  let txt = `${cap}, as redes municipais${uf ? ` de ${uf}` : ""} ${vr}, e as crianças da idade ${vg}.`;
  const a = r.alem_geracao;
  if (a?.redes) {
    const vb = a.perdem === 1 ? "perde" : "perdem";
    txt += ` ${a.perdem.toLocaleString("pt-BR")} das ${a.redes.toLocaleString("pt-BR")} redes com ${a.min_alunos.toLocaleString("pt-BR")} alunos ou mais ${vb} mais de ${a.pp} pontos além da geração.`;
  }
  return txt;
}

/** "−8,6 p.p." */
export const textoPp = (x) => (x == null ? "—" : `${x > 0 ? "+" : x < 0 ? "−" : ""}${Math.abs(x).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} p.p.`);

// #819 (DW-02): a geração até a última edição já nascida. "Até 2029, as
// crianças da idade da pré-escola em SP caem 14,1% (já nasceram). 130 das
// 398 redes com 1.000 alunos ou mais perdem 15% ou mais."
export function textoGeracaoFuturaUf(m, etapa, uf) {
  if (!temFutura(m, etapa)) return "";
  const r = m.resumo.etapas[etapa];
  const v = r.geracao_futura, p = r.perde_futura;
  if (!v || v.pct == null) return "";
  const num = (x) => Math.abs(x).toLocaleString("pt-BR", { maximumFractionDigits: 1 });
  const vb = v.n < 0 ? `caem ${num(v.pct)}%` : v.n > 0 ? `crescem ${num(v.pct)}%` : "ficam estáveis";
  const rot = { creche: "da creche", pre_escola: "da pré-escola" }[etapa];
  let txt = `Até ${p.ano}, as crianças da idade ${rot}${uf ? ` em ${uf}` : ""} ${vb} (já nasceram).`;
  if (p.redes) {
    txt += ` ${p.perdem.toLocaleString("pt-BR")} das ${p.redes.toLocaleString("pt-BR")} redes com ${p.min_alunos.toLocaleString("pt-BR")} alunos ou mais ${p.perdem === 1 ? "perde" : "perdem"} ${p.pct}% ou mais.`;
  }
  return txt;
}
