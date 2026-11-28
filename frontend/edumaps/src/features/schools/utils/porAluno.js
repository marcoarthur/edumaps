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
