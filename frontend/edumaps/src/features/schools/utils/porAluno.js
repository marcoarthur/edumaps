// #619 (QG-02 da P5): "o recurso chegou às escolas que mais precisam?". Os
// textos do bloco "A folha por aluno nas escolas da rede" do painel da rede.
import { faixasMeses } from "@/features/fontes/utils.js";
import { formatBRLCompact } from "./transformFinanceData.js";

const brl = (v) => `R$ ${Math.round(Number(v)).toLocaleString("pt-BR")}`;
const n = (v) => Number(v).toLocaleString("pt-BR");
const escolasTxt = (k) => `${n(k)} ${Number(k) === 1 ? "escola" : "escolas"}`;
// "Nível IV" → "nível IV"
const nivelTxt = (nv) => (nv === "sem INSE" ? "sem INSE" : `INSE ${nv.replace(/^Nível/, "nível")}`);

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
