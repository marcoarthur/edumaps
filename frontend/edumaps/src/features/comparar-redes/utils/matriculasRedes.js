// #790 (DT-03): a evolução das matrículas das redes municipais da UF na
// comparação de redes: o filtro, a ordenação, a frase e o CSV do bloco.
import { variacaoCurta } from "@/shared/utils/matriculasRedes.js";

export const FILTROS = [
  { id: "todas", label: "Todas as redes" },
  { id: "perdeu", label: "Perderam alunos" },
  { id: "perdeu5", label: "Perderam mais de 5%" },
  { id: "perdeu10", label: "Perderam mais de 10%" },
  { id: "ganhou", label: "Ganharam alunos" },
];
export const MIN_ALUNOS = 1000;

/** A rede passa no filtro? (o % só vale com a variação em %, sem base pequena) */
export function passa(r, filtro, minAlunos = 0) {
  if (minAlunos && !((r.de ?? r.ate ?? 0) >= minAlunos)) return false;
  const v = r.variacao;
  if (filtro === "todas") return true;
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
};

/** Filtra e ordena; vazios sempre no fim. */
export function linhasMatriculas(redes, { filtro = "todas", minAlunos = 0, coluna = "variacao", sentido = "asc" } = {}) {
  const v = VAL[coluna] ?? VAL.variacao;
  const s = sentido === "asc" ? 1 : -1;
  return (redes ?? []).filter((r) => passa(r, filtro, minAlunos)).sort((a, b) => {
    const x = v(a), y = v(b);
    if (x == null && y == null) return (a.municipio ?? "").localeCompare(b.municipio ?? "", "pt-BR");
    if (x == null) return 1;
    if (y == null) return -1;
    if (typeof x === "string") return s * x.localeCompare(y, "pt-BR");
    return s * (x - y);
  });
}

/** "469 de 645 redes municipais perderam alunos de 2023 a 2025 e 175 ganharam; a soma das redes -2,4%." */
export function textoResumoMatriculas(m) {
  const r = m?.resumo;
  const ed = m?.edicoes ?? [];
  if (!r || !ed.length) return "";
  const tot = r.total ? `; a soma das redes ${variacaoCurta(r.total)}` : "";
  const sem = r.redes - r.com_variacao;
  const perd = r.perderam === 1 ? "perdeu" : "perderam";
  const ganh = r.ganharam === 1 ? "ganhou" : "ganharam";
  return `${r.perderam} de ${r.redes} redes municipais ${perd} alunos de ${ed[0]} a ${ed[ed.length - 1]} e ${r.ganharam} ${ganh}${tot}.`
    + (sem ? ` ${sem} sem a edição anterior ou a atual.` : "");
}

/** O CSV do bloco, como está na tela. */
export function tabelaMatriculas(m, linhas, uf) {
  const ed = m?.edicoes ?? [];
  const cabecalho = ["uf", "codigo_ibge", "municipio", "porte", `matriculas_${ed[0] ?? ""}`, `matriculas_${ed[ed.length - 1] ?? ""}`,
    "variacao_alunos", "variacao_pct", "base_pequena", "sem_variacao", "repasse_federal_por_aluno", "folha_por_aluno"];
  const out = (linhas ?? []).map((r) => [uf, r.codigo_ibge, r.municipio, r.porte ?? "", r.de ?? "", r.ate ?? "",
    r.variacao?.n ?? "", r.variacao?.pct ?? "", r.variacao?.base_pequena ? "sim" : "não",
    r.variacao ? "" : variacaoCurta(null, r.variacao_motivo), r.repasse_por_aluno ?? "", r.folha_por_aluno ?? ""]);
  out.push([], [`Fonte: ${m?.fonte ?? "Censo Escolar (INEP)"}, edições ${ed.join(", ")}. A rede municipal de cada edição: a escola conta na rede e no município em que estava naquela edição. Sem a edição anterior, sem variação; com menos de ${m?.base_min ?? 30} alunos na primeira, só a diferença em alunos.`]);
  return { cabecalho, linhas: out };
}
