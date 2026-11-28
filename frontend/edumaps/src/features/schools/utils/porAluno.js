// #619 (QG-02 da P5): "o recurso chegou às escolas que mais precisam?". Os
// textos do bloco "A folha por aluno nas escolas da rede" do painel da rede.
import { faixasMeses, brlAprox } from "@/features/fontes/utils.js";
import { formatBRLCompact } from "./transformFinanceData.js";

const brl = (v) => `R$ ${Math.round(Number(v)).toLocaleString("pt-BR")}`;
const n = (v) => Number(v).toLocaleString("pt-BR");
const escolasTxt = (k) => `${n(k)} ${Number(k) === 1 ? "escola" : "escolas"}`;
// "Nível IV" → "nível IV"
const nivelTxt = (nv) => (!nv || nv === "sem INSE" ? "sem INSE" : `INSE ${nv.replace(/^Nível/, "nível")}`);

/** "Em 2025, a folha de cada escola dividida pelas matrículas do Censo 2025 (…)" */
export function textoIntroPorAluno(x, ano) {
  if (!x || x.indisponivel) return "";
  return `${ano ? `Em ${ano}, a` : "A"} folha de cada escola dividida pelas matrículas do Censo ${x.ano_censo}, `
    + `nos meses declarados por escola e completos (${faixasMeses(x.meses)}), levados a 12 meses.`;
}

/**
 * A comparação entre o nível mais baixo e o mais alto com 3 escolas ou mais
 * (só as escolas que não são só de educação infantil): "Nas escolas de
 * nível socioeconômico mais baixo (INSE nível IV, 25 escolas), a mediana é
 * de R$ 6.335 por aluno; nas de INSE nível V (26 escolas), R$ 7.104: as mais
 * vulneráveis recebem menos por aluno."
 */
export function textoComparaNiveis(x) {
  const g = (x?.grupos ?? []).find((y) => y.etapa === "outras");
  const nv = (g?.niveis ?? []).filter((y) => y.nivel !== "sem INSE" && !y.poucas);
  if (nv.length < 2) return "";
  const [baixo, alto] = [nv[0], nv.at(-1)];
  const r = Number(baixo.mediana) / Number(alto.mediana);
  const fim = r < 0.95 ? "as mais vulneráveis recebem menos por aluno"
    : r > 1.05 ? "as mais vulneráveis recebem mais por aluno"
    : "a folha por aluno é praticamente a mesma";
  return `Nas escolas de nível socioeconômico mais baixo (${nivelTxt(baixo.nivel)}, ${escolasTxt(baixo.escolas)}), a mediana é de ${brl(baixo.mediana)} por aluno; `
    + `nas de ${nivelTxt(alto.nivel)} (${escolasTxt(alto.escolas)}), ${brl(alto.mediana)}: ${fim}.`;
}

/** Uma linha por nível: "INSE nível IV · 25 escolas · mediana R$ 6.335 por aluno (de R$ 4.428 a R$ 10.305)" */
export function linhaNivel(y) {
  const faixa = Number(y.escolas) > 1 ? ` (de ${brl(y.min)} a ${brl(y.max)})` : "";
  return `${nivelTxt(y.nivel)} · ${escolasTxt(y.escolas)} · mediana ${brl(y.mediana)} por aluno${faixa}${y.poucas ? " · poucas escolas: leitura frágil" : ""}`;
}

/** "Menor: ESCOLA X (R$ 3.887, INSE nível IV); maior: ESCOLA Y (R$ 21.675, sem INSE)." */
export function textoExtremos(g) {
  if (!g?.menor || !g?.maior || Number(g.escolas) < 2) return "";
  const e = (z) => `${z.escola ?? `escola ${z.cod_inep}`} (${brl(z.por_aluno)}, ${nivelTxt(z.nivel ?? "sem INSE")})`;
  return `Menor folha por aluno: ${e(g.menor)}; maior: ${e(g.maior)}.`;
}

/** O que fica de fora da conta. */
export function textoForaPorAluno(x) {
  if (!x || x.indisponivel) return "";
  const partes = [];
  if (Number(x.secretaria) > 0) partes.push(`${formatBRLCompact(Number(x.secretaria))} da folha no total da Secretaria (sem escola)`);
  if (Number(x.sem_matricula) > 0) partes.push(`${escolasTxt(x.sem_matricula)} com folha e sem matrícula no Censo`);
  partes.push("os meses incompletos ou declarados só na Secretaria");
  return `Ficam de fora: ${partes.slice(0, -1).join(", ")}${partes.length > 1 ? " e " : ""}${partes.at(-1)}.`;
}

/** Sem a conta: "Em 2026, a folha por escola tem só 2 meses completos: …" */
export function textoIndisponivelPorAluno(x, ano) {
  if (!x?.indisponivel) return "";
  return `${ano ? `Em ${ano}, a` : "A"} folha por escola tem só ${n(x.meses)} ${Number(x.meses) === 1 ? "mês completo" : "meses completos"}: `
    + `a folha por aluno nas escolas não é calculada (são precisos ${x.minimo}).`;
}

// ---------------------------------------------------------------------------
// #622 (P1-FA-01 da P1): a folha por aluno da escola contra a rede
// ---------------------------------------------------------------------------
const ETAPA = { outras: "com ensino fundamental ou outras etapas", infantil: "só de educação infantil" };
const um = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });

function posicaoTxt(pos, total) {
  if (Number(total) <= 1) return "a única";
  if (pos === 1) return `a menor das ${n(total)}`;
  if (pos === Number(total)) return `a maior das ${n(total)}`;
  return `a ${n(pos)}ª menor das ${n(total)}`;
}

/**
 * "Em 2025, a folha desta escola foi de R$ 4.002 por aluno (1.292 matrículas
 * no Censo 2025): a menor das 81 escolas da rede com ensino fundamental ou
 * outras etapas, 42% abaixo da mediana delas (R$ 6.922)."
 */
export function textoEscolaPorAluno(x, ano) {
  if (!x || x.indisponivel) return "";
  const d = Number(x.por_aluno) / Number(x.mediana_etapa) - 1;
  const rel = Math.abs(d) < 0.02 ? "igual à mediana delas"
    : `${Math.round(Math.abs(d) * 100)}% ${d < 0 ? "abaixo" : "acima"} da mediana delas`;
  return `${ano ? `Em ${ano}, a` : "A"} folha desta escola foi de ${brl(x.por_aluno)} por aluno (${n(x.matriculas)} matrículas no Censo ${x.ano_censo}): `
    + `${posicaoTxt(x.posicao, x.escolas_etapa)} escolas da rede ${ETAPA[x.etapa]}, ${rel} (${brl(x.mediana_etapa)}).`;
}

/** "Entre as 25 escolas de INSE nível IV, a mediana é R$ 6.523." ou o porquê de não comparar */
export function textoNivelEscola(x) {
  if (!x || x.indisponivel) return "";
  if (x.mediana_nivel != null) return `Entre as ${n(x.escolas_nivel)} escolas de ${nivelTxt(x.nivel)} dessa etapa, a mediana é ${brl(x.mediana_nivel)}.`;
  if (!x.nivel) return "A escola não tem INSE (sem SAEB): a comparação é só pela etapa.";
  return `Há menos de 3 escolas de ${nivelTxt(x.nivel)} nessa etapa: a comparação é só pela etapa.`;
}

/** "Na folha, 8,1 profissionais por 100 alunos, contra 11,4 na mediana dessas escolas: …" */
export function textoProfissionaisEscola(x) {
  if (!x || x.indisponivel || x.prof_100 == null || x.prof_100_mediana == null) return "";
  const r = Number(x.prof_100) / Number(x.prof_100_mediana);
  const fim = r < 0.9 ? "menos gente por aluno ajuda a explicar a folha menor"
    : r > 1.1 ? "mais gente por aluno ajuda a explicar a folha maior"
    : "parecido com as outras escolas: a diferença vem mais do salário e da carga horária";
  return `Na folha, ${um(x.prof_100)} profissionais por 100 alunos, contra ${um(x.prof_100_mediana)} na mediana dessas escolas: ${fim}.`;
}

/** O porquê de não calcular, no painel da escola. */
export function textoIndisponivelEscola(x, ano) {
  if (!x?.indisponivel) return "";
  if (x.indisponivel === "poucos_meses_por_escola") return textoIndisponivelPorAluno(x, ano);
  return "A escola não tem matrícula no Censo para o ano (ou não tem folha nos meses por escola): a folha por aluno não é calculada.";
}

// ---------------------------------------------------------------------------
// #628 (QN-01 da P2): quanto custa levar as escolas à mediana da rede
// ---------------------------------------------------------------------------

/** Os níveis padrão da simulação: o mais baixo com 3 escolas ou mais (sem o "sem INSE"). */
export function niveisPadraoReforco(x, etapa = "outras") {
  const g = (x?.grupos ?? []).find((y) => y.etapa === etapa);
  const nv = (g?.niveis ?? []).filter((y) => y.nivel !== "sem INSE" && !y.poucas);
  return nv.length ? [nv[0].nivel] : [];
}

/**
 * As escolas da etapa e dos níveis escolhidos abaixo da mediana da etapa, e
 * quanto somaria por ano levar cada uma à mediana: (mediana − folha por
 * aluno) × matrículas. Profissionais equivalentes pelo salário total típico
 * do magistério da rede (mediana por mês) × 13.
 */
export function simulaReforco(x, { etapa = "outras", niveis = [], salarioMensal = null } = {}) {
  const g = (x?.grupos ?? []).find((y) => y.etapa === etapa);
  if (!g || !niveis.length) return null;
  const md = Number(g.mediana);
  const escolas = (x.lista ?? []).filter((e) => e.etapa === etapa && niveis.includes(e.nivel ?? "sem INSE")
    && Number(e.por_aluno) < md);
  const total = (x.lista ?? []).filter((e) => e.etapa === etapa && niveis.includes(e.nivel ?? "sem INSE")).length;
  const custo = escolas.reduce((s, e) => s + (md - Number(e.por_aluno)) * Number(e.matriculas), 0);
  const sal = Number(salarioMensal);
  return { mediana: md, total, escolas: escolas.map((e) => e.cod_inep), custo,
    profissionais: sal > 0 ? Math.round(custo / (sal * 13)) : null };
}

const nivelLista = (niveis) => {
  const t = niveis.map((nv) => (nv === "sem INSE" ? "sem INSE" : nv.replace(/^Nível /, "")));
  const com = t.filter((v) => v !== "sem INSE");
  const s = com.length ? `de INSE nível ${com.length > 1 ? `${com.slice(0, -1).join(", ")} ou ${com.at(-1)}` : com[0]}` : "";
  return t.includes("sem INSE") ? (s ? `${s} ou sem INSE` : "sem INSE") : s;
};

/**
 * "Levar à mediana da rede (R$ 6.922 por aluno) as 14 das 25 escolas de INSE
 * nível IV que estão abaixo dela somaria cerca de R$ 9 milhões por ano, o
 * equivalente a cerca de 125 profissionais pelo salário típico do magistério
 * da rede (R$ 5.554 por mês, 13 salários)."
 */
export function textoReforco(sim, niveis, salarioMensal) {
  if (!sim) return "";
  if (!sim.total) return `Não há escolas ${nivelLista(niveis)} nessa etapa.`;
  if (!sim.escolas.length) return sim.total === 1
    ? `A escola ${nivelLista(niveis)} não está abaixo da mediana da rede (${brl(sim.mediana)} por aluno).`
    : `Nenhuma das ${n(sim.total)} escolas ${nivelLista(niveis)} está abaixo da mediana da rede (${brl(sim.mediana)} por aluno).`;
  const prof = sim.profissionais != null
    ? `, o equivalente a cerca de ${n(sim.profissionais)} ${sim.profissionais === 1 ? "profissional" : "profissionais"} pelo salário típico do magistério da rede (${brl(salarioMensal)} por mês, 13 salários)`
    : "";
  return `Levar à mediana da rede (${brl(sim.mediana)} por aluno) as ${n(sim.escolas.length)} das ${n(sim.total)} escolas ${nivelLista(niveis)} que estão abaixo dela `
    + `somaria cerca de ${brlAprox(sim.custo)} por ano${prof}.`;
}


// ---------------------------------------------------------------------------
// #627 (QR-01 da P4): a folha por aluno e o IDEB
// ---------------------------------------------------------------------------

/** "fraca", "moderada"… pelo |r| (convenção usual), com o sinal. */
export function forcaCorrelacao(r) {
  if (r == null) return "";
  const a = Math.abs(Number(r));
  const f = a < 0.2 ? "quase nula" : a < 0.4 ? "fraca" : a < 0.6 ? "moderada" : "forte";
  return a < 0.2 ? f : `${f}, ${Number(r) > 0 ? "positiva" : "negativa"}`;
}

/**
 * "Anos iniciais (IDEB 2023, 73 escolas): correlação de 0,11, quase nula.
 * IDEB médio de 5,34 na metade com menos folha por aluno e de 5,59 na com mais."
 */
export function textoFolhaIdeb(g) {
  if (!g) return "";
  const dec = (v, k = 2) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: k, maximumFractionDigits: k });
  const cab = `${g.rotulo.charAt(0).toUpperCase()}${g.rotulo.slice(1)} (IDEB ${g.ano_ideb}, ${n(g.escolas)} ${g.escolas === 1 ? "escola" : "escolas"})`;
  if (g.correlacao == null) return `${cab}: escolas de menos para a conta.`;
  const metades = g.ideb_metade_menor != null && g.ideb_metade_maior != null
    ? ` IDEB médio de ${dec(g.ideb_metade_menor)} na metade com menos folha por aluno e de ${dec(g.ideb_metade_maior)} na com mais.` : "";
  const poucas = g.escolas < 30 ? " Poucas escolas: não dá para concluir." : "";
  return `${cab}: correlação de ${dec(g.correlacao)}, ${forcaCorrelacao(g.correlacao)}.${metades}${poucas}`;
}

// A rampa ordinal do nível socioeconômico (azul, do mais claro ao mais escuro;
// validada com o validate_palette --ordinal no fundo claro): os níveis presentes
// ocupam as posições em ordem; "sem INSE" em cinza.
const RAMPA_INSE = ["#86b6ef", "#3987e5", "#1c5cab", "#0d366b"];
export const COR_SEM_INSE = "#898781";
export function coresInse(niveis) {
  const ord = [...new Set(niveis.filter((v) => v && v !== "sem INSE"))].sort();
  const passo = ord.length <= 1 ? [1] : ord.length === 2 ? [0, 3] : ord.length === 3 ? [0, 2, 3] : [0, 1, 2, 3];
  const m = new Map(ord.map((v, i) => [v, RAMPA_INSE[passo[Math.min(i, passo.length - 1)]] ?? RAMPA_INSE[3]]));
  return (nv) => (nv && m.has(nv) ? m.get(nv) : COR_SEM_INSE);
}

/**
 * #631 (P1-FA-02 da P1): "IDEB dos anos iniciais (2023): 5,0 nesta escola,
 * contra 5,4 nas 25 escolas de INSE nível IV e 5,6 na rede (72 escolas)."
 */
export function textoIdebEscola(i, nivel) {
  if (!i) return "";
  const dec = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
  const niv = i.mediana_nivel != null ? ` ${dec(i.mediana_nivel)} nas ${n(i.escolas_nivel)} escolas de ${nivelTxt(nivel)} e` : "";
  const d = Number(i.ideb_escola) - Number(i.mediana_rede);
  const rel = Math.abs(d) < 0.05 ? "igual à da rede" : d < 0 ? "abaixo da rede" : "acima da rede";
  return `IDEB ${i.rotulo.startsWith("anos") ? "dos" : "do"} ${i.rotulo} (${i.ano}): ${dec(i.ideb_escola)} nesta escola, contra${niv} ${dec(i.mediana_rede)} na rede (mediana de ${n(i.escolas)} escolas): ${rel}.`;
}
