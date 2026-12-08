// #798 (DU-02 da P1/P2): textos das escolas públicas vizinhas da escola, na
// mesma etapa, ao lado da evolução das matrículas (#780). As regras da série:
// a vizinha que fechou conta como perda de todos os alunos da etapa; a que
// abriu, como ganho, sem +100%.
import { variacaoCurta } from "./matriculasRedes.js";

const num = (v) => Math.round(Number(v)).toLocaleString("pt-BR");
const sinal = (n) => (n > 0 ? `+${num(n)}` : n < 0 ? `−${num(-n)}` : "0");

export const NA_ETAPA = {
  total: "No total da educação básica", creche: "Na creche", pre_escola: "Na pré-escola",
  anos_iniciais: "Nos anos iniciais", anos_finais: "Nos anos finais", medio: "No ensino médio",
  eja: "Na EJA", especial: "Na educação especial",
};

export const REDE_VIZINHA = { municipal: "municipal", estadual: "estadual", federal: "federal" };

/** "500 m", "1 km", "1,4 km" */
export function textoDistancia(m) {
  if (m == null) return "—";
  return m < 1000 ? `${num(m)} m` : `${(m / 1000).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} km`;
}

/** A etapa de partida: a que a escola mais perdeu; senão a primeira que ela oferece; senão o total. */
export function etapaPadrao(r) {
  const et = (r?.etapas || []).filter((e) => e.etapa !== "total");
  const perdas = et.filter((e) => e.escola && e.escola.n < 0).sort((a, b) => a.escola.n - b.escola.n);
  if (perdas.length) return perdas[0].etapa;
  return (et.find((e) => e.escola) || et[0] || r?.etapas?.[0])?.etapa ?? "total";
}

/** A variação de uma vizinha (ou da escola) na etapa: "+16 (+15,4%)", "fechou (−40)", "abriu (+25)". */
export function textoVizinha(x) {
  if (!x) return "—";
  if (x.variacao_motivo === "fechou") return `fechou (${sinal(x.n)})`;
  if (x.variacao_motivo === "abriu") return `abriu (${sinal(x.n)})`;
  if (x.variacao_motivo === "abriu_etapa") return `abriu a etapa (${sinal(x.n)})`;
  const pct = x.variacao?.pct == null ? "" : ` (${variacaoCurta(x.variacao)})`;
  return `${sinal(x.n)}${pct}`;
}

/**
 * A frase: "Na pré-escola, de 2023 a 2025, a escola perdeu 34 aluno(s) (-25,6%).
 * Nas 4 escolas públicas vizinhas a até 1 km com a etapa, as que ganharam
 * somam +45 (2 escolas) e as que perderam somam −74 (2 escolas)."
 */
export function resumoVizinhas(r, etapa) {
  const s = (r?.etapas || []).find((e) => e.etapa === etapa);
  if (!s || !r.edicoes?.length) return "";
  const raio = textoDistancia(r.raio_m);
  const na = NA_ETAPA[etapa] || `Em ${s.rotulo}`;
  const per = `de ${r.edicoes[0]} a ${r.edicoes[r.edicoes.length - 1]}`;
  const e = s.escola;
  let esc;
  if (!e) esc = "a escola não tem a etapa";
  else if (e.variacao_motivo === "abriu" || e.variacao_motivo === "abriu_etapa") esc = `a escola abriu a etapa (${num(e.ate)} aluno(s))`;
  else if (e.variacao_motivo === "fechou") esc = "a escola deixou de ter a etapa";
  else {
    const pct = e.variacao?.pct == null ? "" : ` (${variacaoCurta(e.variacao)})`;
    esc = e.n < 0 ? `a escola perdeu ${num(-e.n)} aluno(s)${pct}` : e.n > 0 ? `a escola ganhou ${num(e.n)} aluno(s)${pct}` : "a escola manteve as matrículas";
  }
  const k = s.escolas;
  let viz;
  if (!k) viz = `Nenhuma escola pública vizinha a até ${raio} tem a etapa.`;
  else if (k === 1) {
    const g = s.ganharam - s.perderam;
    viz = `A única escola pública vizinha a até ${raio} com a etapa ${g > 0 ? `ganhou ${num(g)}` : g < 0 ? `perdeu ${num(-g)}` : "manteve as matrículas"}.`;
  } else {
    const parte = (n, q, verbo) => (q ? `as que ${verbo} somam ${verbo === "ganharam" ? "+" : "−"}${num(n)} (${q} escola${q > 1 ? "s" : ""})` : `nenhuma ${verbo === "ganharam" ? "ganhou" : "perdeu"}`);
    viz = `Nas ${k} escolas públicas vizinhas a até ${raio} com a etapa, ${parte(s.ganharam, s.n_ganharam, "ganharam")} e ${parte(s.perderam, s.n_perderam, "perderam")}.`;
  }
  return `${na}, ${per}, ${esc}. ${viz}`;
}

/** As vizinhas que têm a etapa, da mais perto à mais longe (a API já ordena). */
export const vizinhasNaEtapa = (r, etapa) => (r?.escolas || []).filter((x) => x.etapas?.[etapa]);
