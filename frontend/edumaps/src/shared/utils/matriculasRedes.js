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

// #807 (DV-01 da P2/P3/P1): as edições seguintes cuja coorte já nasceu (a
// pré-escola até onde os nascidos cobrem; a creche quase sempre "ainda
// nascendo"). A variação é contra a última edição do Censo.
const pctCurto = (v) => `${v.pct > 0 ? "+" : ""}${Number(v.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`;

/** A série da geração: as edições do Censo e as seguintes ({ano, total, futura, preliminar}). */
export function serieGeracao(n) {
  if (!n?.anos?.length) return [];
  return [...n.anos.map((a) => ({ ...a, futura: false })), ...(n.proximas || []).map((a) => ({ ...a, futura: true }))];
}

/**
 * "As crianças da idade da pré-escola de 2029 já nasceram: 6.436 em Taubaté,
 * -11,8% sobre as 7.295 da edição de 2025 (a de 2029 com dado preliminar)."
 * Na creche: "A geração da creche dos próximos anos ainda está nascendo: ...".
 */
export function textoProximas(n, etapa, onde) {
  if (!n || !IDADE_DA[etapa]) return "";
  const p = n.proximas || [];
  if (!p.length) {
    if (n.proximas_motivo !== "nascendo") return "";
    const prox = (n.anos?.[n.anos.length - 1]?.ano ?? 0) + 1;
    return `A geração ${IDADE_DA[etapa].replace(/ \(.*\)/, "")} dos próximos anos ainda está nascendo: a de ${prox} inclui os bebês nascidos até março de ${prox}.`;
  }
  const ult = n.anos?.[n.anos.length - 1], fim = p[p.length - 1];
  if (fim?.total == null || ult?.total == null) return "";
  const lugar = onde ? ` em ${onde}` : "";
  const v = n.variacao_proximas;
  const comp = v && v.pct != null ? `, ${pctCurto(v)} sobre as ${num(ult.total)} da edição de ${ult.ano}` : "";
  const pre = fim.preliminar ? ` (a de ${fim.ano} com dado preliminar)` : "";
  return `As crianças da idade ${IDADE_DA[etapa]} de ${fim.ano} já nasceram: ${num(fim.total)}${lugar}${comp}${pre}.`;
}

/** As próximas da etapa no painel da rede (o objeto das outras redes). */
export const textoProximasRedes = (o, etapa) =>
  textoProximas(nascidosDa(o, etapa), etapa, (o?.municipios || []).map((m) => m.nome).join(", "));

/**
 * O mercado (#807): "Crianças da idade da pré-escola (4 e 5 anos) nascidas em
 * São José dos Campos: 16.000 na edição de 2023 e 15.000 na de 2025 (-6,2%)."
 */
export function textoGeracao(g) {
  if (!g?.anos?.length) return "";
  const a0 = g.anos[0], a1 = g.anos[g.anos.length - 1];
  const onde = g.municipio?.nome;
  if (a0.total == null || a1.total == null) return `A série do SINASC ainda não cobre todas as idades da coorte em ${onde || "no município"}.`;
  return `Crianças da idade ${IDADE_DA[g.etapa]} nascidas ${onde ? `em ${onde}` : "no município"}: ${num(a0.total)} na edição de ${a0.ano} e ${num(a1.total)} na de ${a1.ano} (${variacaoCurta(g.variacao, g.variacao_motivo)}).`;
}

// #809 (DV-03 da P1/P6): no painel público da escola, as crianças da idade
// do município ao lado da escola e da rede, na creche e na pré-escola, e na
// pré as que já nasceram para as próximas edições (#807). Frase neutra.
const NA = { creche: "Na creche", pre_escola: "Na pré-escola" };

/** A variação da geração da etapa no painel da escola, ou undefined. */
export const geracaoDaEscola = (d, etapa) => (NA[etapa] ? d?.geracao?.etapas?.[etapa] : undefined);

/**
 * "Na pré-escola: a escola -25,6%; a rede municipal de Taubaté -5,7%; as
 * crianças da idade em Taubaté -8,1%; as de 2029 já nasceram: -11,8% sobre 2025."
 */
export function textoGeracaoEscola(d, etapa) {
  const g = geracaoDaEscola(d, etapa);
  const e = (d?.etapas || []).find((x) => x.etapa === etapa);
  if (!g || !e || (!g.variacao && !g.variacao_motivo)) return "";
  const onde = d.geracao.municipio?.nome;
  const partes = [`a escola ${variacaoCurta(e.variacao, e.variacao_motivo)}`];
  const er = d.rede ? etapaDa(d.rede, etapa) : null;
  if (er) partes.push(`a ${d.rede.rotulo} ${variacaoCurta(er.variacao, er.variacao_motivo)}`);
  partes.push(`as crianças da idade${onde ? ` em ${onde}` : ""} ${variacaoCurta(g.variacao, g.variacao_motivo)}${g.preliminar ? " (com nascidos de dado preliminar)" : ""}`);
  const p = g.proximas || [], vp = g.variacao_proximas;
  if (p.length && vp && vp.pct != null) partes.push(`as de ${p[p.length - 1].ano} já nasceram: ${variacaoCurta(vp)} sobre ${vp.de}`);
  return `${NA[etapa]}: ${partes.join("; ")}.`;
}
