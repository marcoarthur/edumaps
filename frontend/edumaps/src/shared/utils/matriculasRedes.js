// #789 (DT-02): textos das outras redes do município e da rede da escola, ao
// lado da evolução das matrículas (#780). As mesmas regras: sem a edição
// anterior não há variação; com base pequena, só a diferença em alunos.

const num = (v) => Math.round(Number(v)).toLocaleString("pt-BR");

/** A variação curta: "+1,5%", "-3,3%", "+8 alunos" (base pequena) ou "sem a edição anterior". */
export function variacaoCurta(v, motivo) {
  if (!v) {
    // #799: a rede sem a etapa nas duas edições, ou que abriu a etapa no período
    if (motivo === "sem_etapa") return "—";
    if (motivo === "abriu_etapa") return "abriu a etapa";
    return motivo === "sem_edicao_atual" ? "sem a edição atual" : "sem a edição anterior";
  }
  if (v.pct == null) return `${v.n > 0 ? "+" : v.n < 0 ? "-" : ""}${num(Math.abs(v.n))} aluno(s)`;
  return `${v.pct > 0 ? "+" : ""}${Number(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`;
}

/** A etapa de uma rede ({etapas}) ou undefined. */
export const etapaDa = (rede, etapa) => (rede?.etapas || []).find((e) => e.etapa === etapa);

/** As etapas que o município tem (as da linha do total), para o seletor. */
export function etapasDoMunicipio(o) {
  const tot = (o?.redes || []).find((r) => r.rede === "total");
  return tot ? tot.etapas.map((e) => ({ etapa: e.etapa, rotulo: e.rotulo })) : [];
}

/**
 * A frase de cima: "Em Taubaté, de 2023 a 2025, em Anos iniciais: rede
 * municipal -4,1%, rede estadual sem a edição anterior, escolas privadas
 * +0,7%; o município -2,9%."
 */
export function resumoRedes(o, etapa) {
  if (!o?.redes?.length || !o.edicoes?.length) return "";
  const rot = etapasDoMunicipio(o).find((e) => e.etapa === etapa)?.rotulo || "";
  const onde = (o.municipios || []).map((m) => m.nome).join(", ");
  const partes = o.redes.filter((r) => r.rede !== "total").map((r) => {
    const e = etapaDa(r, etapa);
    return e ? `${r.rotulo.toLowerCase()} ${variacaoCurta(e.variacao, e.variacao_motivo)}` : null;
  }).filter(Boolean);
  const tot = etapaDa(o.redes.find((r) => r.rede === "total"), etapa);
  const fim = tot ? `; o município ${variacaoCurta(tot.variacao, tot.variacao_motivo)}` : "";
  return `${onde ? `Em ${onde}, de` : "De"} ${o.edicoes[0]} a ${o.edicoes[o.edicoes.length - 1]}, em ${rot}: ${partes.join(", ")}${fim}.`;
}

// #801 (DU-05 da P2/P6): as crianças da idade da etapa nascidas no município
// (SINASC, pela residência da mãe), na coorte de cada edição, ao lado da
// variação das matrículas de todas as redes. Só creche e pré-escola.
const IDADE_DA = { creche: "da creche (0 a 3 anos)", pre_escola: "da pré-escola (4 e 5 anos)" };

/** Os nascidos da etapa ({anos, variacao, preliminar}) ou undefined. */
export const nascidosDa = (o, etapa) => o?.nascidos?.etapas?.[etapa];

/**
 * "Crianças da idade da pré-escola (4 e 5 anos) nascidas em Taubaté: 7.912 na
 * edição de 2023 e 7.300 na de 2025 (-7,7%). As matrículas de todas as redes
 * do município na etapa: -6,3%."
 */
export function textoNascidos(o, etapa) {
  const n = nascidosDa(o, etapa);
  if (!n || !IDADE_DA[etapa]) return "";
  const onde = (o.municipios || []).map((m) => m.nome).join(", ");
  const a0 = n.anos?.[0], a1 = n.anos?.[n.anos.length - 1];
  const cab = `Crianças da idade ${IDADE_DA[etapa]} nascidas ${onde ? `em ${onde}` : "no município"}`;
  if (a0?.total == null || a1?.total == null) return `${cab}: a série do SINASC ainda não cobre todas as idades da coorte.`;
  const pre = n.preliminar ? " (com nascidos de dado preliminar)" : "";
  let txt = `${cab}: ${num(a0.total)} na edição de ${a0.ano} e ${num(a1.total)} na de ${a1.ano} (${variacaoCurta(n.variacao, n.variacao_motivo)})${pre}.`;
  const tot = etapaDa((o.redes || []).find((r) => r.rede === "total"), etapa);
  if (tot) txt += ` As matrículas de todas as redes do município na etapa: ${variacaoCurta(tot.variacao, tot.variacao_motivo)}.`;
  return txt;
}
