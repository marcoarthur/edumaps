// src/features/comparar-redes/utils/comparar.js
// #648 (QG-04 da P5): funções puras da página de comparar redes.
import { PORTES } from "@/features/ranking-recorte/constants.js";

export const ETAPAS = [
  { id: "anos_iniciais", label: "Anos iniciais" },
  { id: "anos_finais", label: "Anos finais" },
];

const MESES = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"];

export const brl = (v) => (v == null ? "—" : `R$ ${Math.round(v).toLocaleString("pt-BR")}`);
export const pct = (v) => (v == null ? "—" : `${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}%`);
export const dec = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 }));
export const int = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR"));

/** O IDEB da rede na etapa, ou null. */
export function idebDa(rede, etapa) {
  return rede?.ideb?.[etapa]?.ideb ?? null;
}

/** O ano da rede tem os 12 meses por escola e nenhum estimado (pela metade ou faltando). */
export function anoCompleto(rede) {
  return (rede.meses ?? 0) >= 12 && !(rede.meses_estimados ?? rede.meses_incompletos ?? []).length;
}

/** #663/#667 (QG-11/QG-13 da P5): a estimativa da rede é frágil (soma mais de 10% à declarada). */
export function fragil(rede) {
  return !!rede?.estimativa_fragil;
}

/** #667: o peso da estimativa, "+18,2% sobre a declarada" (vazio sem estimativa). */
export function textoPeso(rede) {
  const p = rede?.peso_estimativa;
  if (p == null || !(rede.meses_estimados ?? []).length) return "";
  return `+${dec(p)}% sobre a declarada`;
}

/**
 * #663: de que depende a marca "gasta mais e entrega menos" da rede: também
 * com a folha declarada, ou só com a estimada; e se a estimativa é frágil.
 */
export function textoDependencia(rede, etapa) {
  if (!marcada(rede, etapa)) return "";
  const n = (rede.meses_estimados ?? []).length;
  const meses = `${n} ${n === 1 ? "mês estimado" : "meses estimados"}`;
  const peso = textoPeso(rede);
  const dep = rede.gasta_mais_entrega_menos_declarada?.[etapa]
    ? "também com a folha declarada"
    : `só com a estimada (${meses}${peso ? `, ${peso}` : ""})`;
  if (!fragil(rede)) return dep;
  // #667: o peso e os meses ditos uma vez só
  return dep.startsWith("só") ? `${dep}; estimativa frágil` : `${dep}; estimativa frágil (${peso}; ${meses})`;
}

/** #658: a declarada difere da estimada (a tela mostra as duas). */
export function temEstimada(rede) {
  return rede?.folha_por_aluno_declarada != null && rede.folha_por_aluno_declarada !== rede.folha_por_aluno;
}

/** #650: a rede tem a marca de declaração parcial provável. */
export function parcial(rede) {
  return !!rede?.declaracao_parcial;
}

/** #650: a frase da declaração parcial provável (razão contra o critério). */
export function textoParcial(p) {
  if (!p) return "";
  const ref = p.base === "uf" ? `mediana da UF: ${dec(p.mediana)}` : "corte fixo: 30";
  return `declaração parcial provável: ${dec(p.razao)} alunos por profissional do magistério (${int(p.magisterio)} para ${int(p.matriculas)} alunos; ${ref})`;
}

/** #650: a nota neutra da parte do Fundeb. */
export function textoFundebNota(nota, descartada = null) {
  // #664 (QG-12 da P5): a estimativa passaria de 100% e a declarada não
  if (nota === "estimativa_acima_100")
    return `Fundeb: a estimativa passaria de 100%${descartada != null ? ` (${pct(descartada)})` : ""}; os meses estimados podem ter sido pagos por outra fonte, vale a declarada`;
  if (nota === "acima_100") return "Fundeb na folha acima de 100%: pode ser saldo do ano anterior ou erro de declaração";
  if (nota === "abaixo_50") return "Fundeb na folha abaixo de 50%: confira no painel da rede";
  return "";
}

/**
 * Os avisos de comparação de uma rede, em frases curtas: meses que faltam
 * ou vieram pela metade (a folha por aluno fica abaixo da real), ano não
 * comparável ao anterior, sem DCA do Fundeb.
 */
export function avisos(rede, etapa = null) {
  const a = [];
  if (etapa && excluidaPelaEstimativa(rede, etapa)) a.push("sairia do quadro só pela estimativa das outras redes do porte");   // #668
  if (rede.declaracao_parcial) a.push(textoParcial(rede.declaracao_parcial));   // #650
  // #675 (QG-17 da P5): escolas municipais sem nenhuma linha na folha
  const sf = rede.escolas_sem_folha;
  if (sf?.aviso) a.push(`${sf.n} ${sf.n === 1 ? "escola municipal" : "escolas municipais"} sem folha (${Number(sf.pct).toLocaleString("pt-BR", { maximumFractionDigits: 1 })}% das matrículas): a comparação entre as escolas no painel fica distorcida`);
  if ((rede.meses ?? 0) < 12) a.push(`${rede.meses ?? 0} de 12 meses por escola`);
  const inc = rede.meses_incompletos ?? [];
  // #658: os meses pela metade e os que faltam entram no mês típico da rede
  const est = rede.meses_estimados ?? inc;
  if (est.length) a.push(`${rede.estimativa_fragil ? "estimativa frágil, " : ""}${est.length === 1 ? "estimado" : "estimados"} no mês típico: ${est.map((m) => MESES[m - 1]).join(", ")}${rede.peso_estimativa != null ? ` (+${dec(rede.peso_estimativa)}% sobre a declarada)` : ""}`);   // #663/#667
  if (rede.comparavel_ano_anterior === false) a.push("declaração mudou no ano");
  if (rede.fundeb_parte_70 == null) a.push("sem DCA do Fundeb no ano");
  const nf = textoFundebNota(rede.fundeb_nota, rede.fundeb_estimada_descartada);   // #650/#664
  if (nf) a.push(nf);
  return a;
}

const VALOR = {
  municipio: (r) => r.municipio ?? "",
  matriculas: (r) => r.matriculas,
  variacao_matriculas: (r) => r.variacao_matriculas?.pct ?? null,   // #790
  folha_por_aluno: (r) => r.folha_por_aluno,
  fundeb_parte_70: (r) => r.fundeb_parte_70,
  abaixo_piso: (r) => r.abaixo_piso_pct,   // #655: ordena pela proporção
  anos_iniciais: (r) => idebDa(r, "anos_iniciais"),
  anos_finais: (r) => idebDa(r, "anos_finais"),
  meses: (r) => r.meses,
  vs_mediana_porte: (r) => r.vs_mediana_porte,   // #651
  inse: (r) => r.inse?.media ?? null,   // #677
};

/**
 * Ordena as redes pela coluna; vazios sempre no fim, nos dois sentidos.
 * @param {Array<object>} redes
 * @param {string} coluna
 * @param {"asc"|"desc"} sentido
 */
export function ordenar(redes, coluna, sentido = "desc", etapa = "anos_iniciais") {
  // #654: o IDEB contra o porte segue a etapa escolhida
  const v = coluna === "ideb_vs_porte" ? (r) => r.ideb_vs_mediana_porte?.[etapa] ?? null
    : coluna === "variacao_ideb" ? (r) => idebVariacao(r, etapa)   // #916
    : (VALOR[coluna] ?? VALOR.folha_por_aluno);
  const s = sentido === "asc" ? 1 : -1;
  return [...(redes ?? [])].sort((a, b) => {
    const x = v(a), y = v(b);
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    if (typeof x === "string") return s * x.localeCompare(y, "pt-BR");
    return s * (x - y);
  });
}

/**
 * A leitura da tabela numa frase: a faixa da folha por aluno entre as redes
 * com folha e quantas têm mês faltando ou pela metade (folha abaixo da real).
 * #650: as de declaração parcial provável ficam fora da faixa, e a frase diz.
 */
export function resumo(dados) {
  const todas = (dados?.redes ?? []).filter((r) => r.folha_por_aluno != null);
  const fora = todas.filter(parcial);
  const base = todas.filter((r) => !parcial(r));
  const nomes = fora.length <= 3
    ? fora.map((r) => r.municipio).join(", ").replace(/, ([^,]*)$/, " e $1")
    : `${fora.length} redes`;
  const aviso = fora.length
    ? ` ${nomes} ${fora.length === 1 ? "fica" : "ficam"} fora da faixa: declaração parcial provável (poucos profissionais do magistério para o tamanho da rede).`
    : "";
  if (base.length < 2) return aviso.trim();
  const ord = ordenar(base, "folha_por_aluno", "desc");
  const [maior, menor] = [ord[0], ord[ord.length - 1]];
  const vezes = menor.folha_por_aluno > 0 ? maior.folha_por_aluno / menor.folha_por_aluno : null;
  const inc = base.filter((r) => !anoCompleto(r)).length;
  return `Entre as ${base.length} redes com folha, a folha por aluno vai de ${brl(menor.folha_por_aluno)} (${menor.municipio})`
    + ` a ${brl(maior.folha_por_aluno)} (${maior.municipio})${vezes ? `, ${dec(vezes)} vez${vezes >= 2 ? "es" : ""} a menor` : ""}.`
    + (inc ? ` ${inc === base.length ? "Todas têm" : `${inc} ${inc > 1 ? "têm" : "tem"}`} mês pela metade ou faltando no ano: nelas, a folha por aluno é estimada, com esses meses no mês típico da rede.` : "")
    + aviso;
}

/** Raio do ponto pela matrícula (área proporcional), de 4 a 14 px. */
export function raio(matriculas, max) {
  if (!matriculas || !max) return 4;
  return 4 + 10 * Math.sqrt(matriculas / max);
}

/** #655 (QG-08 da P5): a proporção abaixo do piso com o número ("87% · 20 de 23"). */
export function textoPiso(r) {
  if (r?.abaixo_piso_pct == null) return r?.abaixo_piso == null ? "—" : int(r.abaixo_piso);
  return `${pct(r.abaixo_piso_pct)} · ${int(r.abaixo_piso)} de ${int(r.piso_base)}`;
}

/** #651: a diferença para a mediana do porte, com sinal ("+73,3%", "−2,3%", "0%"). */
export function vsMediana(v) {
  if (v == null) return "—";
  const t = Math.abs(v).toLocaleString("pt-BR", { maximumFractionDigits: 1 });
  return v > 0 ? `+${t}%` : v < 0 ? `−${t}%` : "0%";
}

/** #651: o quantil p (0 a 1) por interpolação linear; null sem valores. */
export function quantil(valores, p) {
  const v = [...valores].filter((x) => x != null).sort((a, b) => a - b);
  if (!v.length) return null;
  const k = (v.length - 1) * p, f = Math.floor(k), c = Math.min(f + 1, v.length - 1);
  return v[f] + (v[c] - v[f]) * (k - f);
}

/**
 * #651 (QG-06 da P5): a faixa central (P25 a P75) e a mediana dos dois eixos
 * do gráfico, sem as redes de declaração parcial provável; null com menos de
 * 4 redes.
 */
export function faixaCentral(redes, etapa) {
  const base = (redes ?? []).filter((r) => !parcial(r) && r.folha_por_aluno != null && idebDa(r, etapa) != null);
  if (base.length < 4) return null;
  const eixo = (vals) => ({ p25: quantil(vals, 0.25), med: quantil(vals, 0.5), p75: quantil(vals, 0.75) });
  return { n: base.length, x: eixo(base.map((r) => r.folha_por_aluno)), y: eixo(base.map((r) => idebDa(r, etapa))) };
}

/** #651: a rede fica fora de 1,5 vez a faixa central em algum eixo. */
export function foraDaFaixa(rede, faixa, etapa) {
  if (!faixa || parcial(rede)) return false;
  const fora = (v, e) => {
    const d = 1.5 * (e.p75 - e.p25);
    return v != null && (v < e.p25 - d || v > e.p75 + d);
  };
  return fora(rede.folha_por_aluno, faixa.x) || fora(idebDa(rede, etapa), faixa.y);
}

/** #651: a faixa em frase. */
export function textoFaixa(faixa, etapa) {
  if (!faixa) return "";
  const rot = ETAPAS.find((e) => e.id === etapa)?.label.toLowerCase() ?? etapa;
  return `A faixa sombreada é a metade central das ${faixa.n} redes: folha por aluno de ${brl(faixa.x.p25)} a ${brl(faixa.x.p75)}`
    + ` (mediana ${brl(faixa.x.med)}) e IDEB dos ${rot} de ${dec(faixa.y.p25)} a ${dec(faixa.y.p75)} (mediana ${dec(faixa.y.med)}).`
    + " Têm o nome as redes bem fora dela (a mais de 1,5 vez a largura da faixa) e as de declaração parcial provável.";
}

/** #651: o nome sem acento e em minúsculas, para a busca. */
export function normalizar(t) {
  return String(t ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}

/** O endereço da página com os filtros. */
export function endereco({ uf, ano, porte, etapa, destaque = null }) {
  const q = new URLSearchParams();
  if (uf) q.set("uf", uf);
  if (ano) q.set("ano", String(ano));
  if (porte) q.set("porte", porte);
  if (etapa && etapa !== "anos_iniciais") q.set("etapa", etapa);
  if (destaque) q.set("destaque", destaque);   // #651
  return `/municipio/comparar-redes?${q}`;
}

/**
 * #651: a posição dos nomes no gráfico, sem sobrepor. Cada nome tenta à
 * direita do ponto, à esquerda, acima e abaixo; o que não cabe sem colidir
 * com outro nome ou sair da área fica sem nome (está na tabela e na dica).
 * Os prioritários (destaque) entram primeiro.
 * @param {Array<{ id: string, x: number, y: number, r: number, texto: string, prioridade?: number }>} itens
 * @param {{ x0: number, x1: number, y0: number, y1: number }} area
 * @param {number} [px] largura média de um caractere
 * @returns {Map<string, { x: number, y: number, anchor: "start"|"end"|"middle" }>}
 */
export function posicionarNomes(itens, area, px = 5.6) {
  const caixas = [];
  const out = new Map();
  const ord = [...itens].sort((a, b) => (b.prioridade ?? 0) - (a.prioridade ?? 0));
  const colide = (c) => caixas.some((o) => c.x0 < o.x1 && c.x1 > o.x0 && c.y0 < o.y1 && c.y1 > o.y0);
  const dentro = (c) => c.x0 >= area.x0 && c.x1 <= area.x1 && c.y0 >= area.y0 && c.y1 <= area.y1;
  for (const it of ord) {
    const w = it.texto.length * px, h = 11;
    const opcoes = [
      { x: it.x + it.r + 3, y: it.y + 3, anchor: "start", c: { x0: it.x + it.r + 3, x1: it.x + it.r + 3 + w, y0: it.y - 7, y1: it.y + 4 } },
      { x: it.x - it.r - 3, y: it.y + 3, anchor: "end", c: { x0: it.x - it.r - 3 - w, x1: it.x - it.r - 3, y0: it.y - 7, y1: it.y + 4 } },
      { x: it.x, y: it.y - it.r - 4, anchor: "middle", c: { x0: it.x - w / 2, x1: it.x + w / 2, y0: it.y - it.r - 4 - h + 3, y1: it.y - it.r - 2 } },
      { x: it.x, y: it.y + it.r + 11, anchor: "middle", c: { x0: it.x - w / 2, x1: it.x + w / 2, y0: it.y + it.r + 2, y1: it.y + it.r + 13 } },
    ];
    const ok = opcoes.find((o) => dentro(o.c) && !colide(o.c));
    if (!ok) continue;
    caixas.push(ok.c);
    out.set(it.id, { x: ok.x, y: ok.y, anchor: ok.anchor });
  }
  return out;
}

/** #654 (QG-07 da P5): a rede gasta mais e entrega menos que as semelhantes na etapa. */
export function marcada(rede, etapa) {
  return !!rede?.gasta_mais_entrega_menos?.[etapa];
}

/**
 * #668 (QG-14 da P5): a rede que a folha declarada marcaria e a estimada não
 * marca. A estimada da própria rede nunca fica abaixo da declarada: ela sai
 * porque a estimativa das outras redes do porte subiu o corte.
 */
export function excluidaPelaEstimativa(rede, etapa) {
  return !marcada(rede, etapa) && !!rede?.gasta_mais_entrega_menos_declarada?.[etapa];
}

/** #668: as excluídas pela estimativa, da maior folha por aluno para a menor. */
export function excluidasPelaEstimativa(redes, etapa) {
  return (redes ?? []).filter((r) => excluidaPelaEstimativa(r, etapa))
    .sort((a, b) => (b.folha_por_aluno ?? 0) - (a.folha_por_aluno ?? 0));
}

/** #668: a frase da excluída, com o corte do porte (3º quartil) nas duas folhas. */
export function textoExcluida(rede, criterio) {
  const q = criterio?.portes?.[rede.porte];
  const decl = q?.folha_declarada?.p75;
  const est = q?.folha?.p75;
  const fd = rede.folha_por_aluno_declarada ?? rede.folha_por_aluno;
  const base = rede.folha_por_aluno !== fd
    ? `folha por aluno ${brl(fd)} declarada, ${brl(rede.folha_por_aluno)} estimada`
    : `folha por aluno ${brl(fd)}`;
  if (decl == null || est == null) return `${base}; sairia só pela estimativa das outras redes do porte`;
  return `${base}, acima do corte do porte com a declarada (${brlCorte(decl)}) e abaixo com a estimada (${brlCorte(est)}):`   // #671: o corte como na tabela
    + " o corte subiu com a estimativa das outras redes do porte";
}

/**
 * #671 (QG-15 da P5): os cortes de um porte na etapa: as redes na conta da
 * folha e do IDEB, o 3º quartil da folha (estimada e declarada) e o 1º
 * quartil do IDEB; avaliado só com o mínimo de redes nas duas contas.
 */
export function cortesPorte(criterio, porte, etapa) {
  const q = criterio?.portes?.[porte];
  if (!q) return null;
  const min = criterio?.min_redes ?? 5;
  const nFolha = q.folha?.n ?? 0;
  const nIdeb = q.ideb?.[etapa]?.n ?? 0;
  return {
    porte, n_folha: nFolha, n_ideb: nIdeb,
    folha_p75: q.folha?.p75 ?? null, folha_p75_declarada: q.folha_declarada?.p75 ?? null,
    ideb_p25: q.ideb?.[etapa]?.p25 ?? null,
    avaliado: nFolha >= min && nIdeb >= min,
  };
}

/** #671: os cortes de todos os portes da resposta, do menor ao maior. */
export function linhasCortes(criterio, etapa) {
  return PORTES.map((p) => cortesPorte(criterio, p.id, etapa)).filter(Boolean);
}

/** #671: o corte como foi calculado (os centavos e a 2ª casa do IDEB não somem no arredondamento). */
export const brlCorte = (v) => (v == null ? "—" : `R$ ${Number(v).toLocaleString("pt-BR", { maximumFractionDigits: 2, minimumFractionDigits: Number.isInteger(v) ? 0 : 2 })}`);
export const idebCorte = (v) => (v == null ? "—" : Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 2 }));

/** #671: a regra do cálculo dos cortes, em frase. */
export function textoRegraCortes(minRedes = 5) {
  return "Os quartis são calculados por interpolação linear entre as redes do porte com folha no ano, sem as de declaração parcial provável;"
    + ` o porte só é avaliado com ${minRedes} redes ou mais na conta da folha e na do IDEB da etapa.`;
}

/**
 * #672 (QG-16 da P5): por que a rede ficou fora da avaliação na etapa (um
 * motivo, nesta ordem): "porte" (o porte tem menos redes que o mínimo na
 * conta da folha ou do IDEB), "parcial" (declaração parcial provável),
 * "sem_ideb" (sem IDEB da rede na etapa); null quando foi avaliada.
 */
export function foraDaAvaliacao(rede, criterio, etapa) {
  if (!criterio?.portes) return null;   // sem o critério, não há o que dizer
  const c = cortesPorte(criterio, rede?.porte, etapa);
  if (!c || !c.avaliado) return "porte";
  if (rede.declaracao_parcial) return "parcial";
  if (idebDa(rede, etapa) == null) return "sem_ideb";
  return null;
}

export const MOTIVOS_FORA = {
  porte: (min) => `porte com menos de ${min} redes`,
  parcial: () => "declaração parcial provável",
  sem_ideb: (_m, rot) => `sem IDEB da rede nos ${rot}`,
};

/** #672: o alcance da avaliação na etapa: redes, matrículas e folha, avaliadas e fora por motivo. */
export function alcance(redes, criterio, etapa) {
  const tot = { n: 0, matriculas: 0, folha: 0 };
  const grupos = { avaliadas: { n: 0, matriculas: 0, folha: 0, redes: [] } };
  for (const r of redes ?? []) {
    const m = foraDaAvaliacao(r, criterio, etapa) ?? "avaliadas";
    const g = (grupos[m] ??= { n: 0, matriculas: 0, folha: 0, redes: [] });
    for (const x of [g, tot]) { x.n += 1; x.matriculas += r.matriculas ?? 0; x.folha += r.folha_total ?? 0; }
    g.redes.push(r);
  }
  const parte = (g, k) => (tot[k] ? (100 * g[k]) / tot[k] : 0);
  const fmt = (g) => g && { ...g, pct_matriculas: parte(g, "matriculas"), pct_folha: parte(g, "folha"),
    redes: [...g.redes].sort((a, b) => (b.matriculas ?? 0) - (a.matriculas ?? 0)) };
  return { total: tot.n, avaliadas: fmt(grupos.avaliadas),
    fora: ["porte", "parcial", "sem_ideb"].filter((k) => grupos[k]).map((k) => ({ motivo: k, ...fmt(grupos[k]) })) };
}

const pct0 = (v) => (v > 0 && v < 0.5 ? "menos de 1%" : `${Math.round(v).toLocaleString("pt-BR")}%`);

/** #672: a frase do alcance. */
export function textoAlcance(a, rot) {
  if (!a?.total) return "";
  const v = a.avaliadas;
  return `Avaliadas nos ${rot}: ${int(v.n)} de ${int(a.total)} redes com folha (${pct0(v.pct_matriculas)} das matrículas e ${pct0(v.pct_folha)} da folha dessas redes).`
    + (a.fora.length ? " As demais ficam fora do quadro:" : "");
}

/** #672: a linha de um motivo, com os nomes só no do porte (onde estão as redes grandes). */
export function textoMotivoFora(f, min, rot) {
  const base = `${MOTIVOS_FORA[f.motivo](min, rot)}: ${int(f.n)} ${f.n === 1 ? "rede" : "redes"} (${pct0(f.pct_matriculas)} das matrículas)`;
  return f.motivo === "porte" ? `${base}: ${f.redes.map((r) => r.municipio).join(", ")}` : base;
}

/** #677 (QG-18 da P5): o INSE da rede na tabela, com a cobertura ("4,82 · 6 de 15"). */
export function textoInse(rede) {
  const x = rede?.inse;
  if (!x?.escolas) return "—";
  if (x.media == null) return `sem INSE · 0 de ${x.escolas}`;
  return `${idebCorte(x.media)} · ${x.escolas_com} de ${x.escolas}`;
}

/** #677: a rede está no 1º quartil do INSE das redes da UF. */
export function inseBaixo(rede) {
  return !!rede?.inse?.baixo;
}

/** #677: o INSE no quadro, com a marca e a cobertura. */
export function textoInseQuadro(rede, criterio) {
  const x = rede?.inse;
  if (!x?.escolas || x.media == null) return `sem INSE das escolas${x?.escolas ? ` (0 de ${x.escolas})` : ""}`;
  const cob = `INSE de ${x.escolas_com} de ${x.escolas} ${x.escolas === 1 ? "escola" : "escolas"}`;
  return `INSE ${idebCorte(x.media)}${x.baixo ? `, no 1º quartil da UF (até ${idebCorte(criterio?.p25)})` : ""} (${cob})`;
}

/** #679 (QG-19 da P5): a marca na comparação com redes de INSE parecido (o mesmo porte e a mesma metade do INSE da UF). */
export function textoInseParecido(rede, etapa) {
  const v = rede?.gasta_mais_entrega_menos_inse?.[etapa];
  if (v == null) return "sem comparação com INSE parecido";
  return v ? "também entre as de INSE parecido" : "não entre as de INSE parecido";
}

/** #679: as redes que só seriam marcadas entre as de INSE parecido, da maior folha por aluno para a menor. */
export function soComInseParecido(redes, etapa) {
  return (redes ?? []).filter((r) => !marcada(r, etapa) && r.gasta_mais_entrega_menos_inse?.[etapa])
    .sort((a, b) => (b.folha_por_aluno ?? 0) - (a.folha_por_aluno ?? 0));
}

/** #679: a regra do grupo em frase. */
export function textoRegraInseParecido(c) {
  if (c?.mediana == null) return "";
  return `INSE parecido: o mesmo porte e a mesma metade do INSE das redes da UF (até ${idebCorte(c.mediana)} ou acima),`
    + ` com o mesmo critério e o mínimo de ${c.min_redes ?? 5} redes no grupo. É uma leitura de sensibilidade: a seleção acima não muda.`;
}

/** #681 (QG-20 da P5): a rede marcada resiste à folha declarada e ao INSE parecido (null sem a comparação do INSE). */
export function resisteDuas(rede, etapa) {
  if (!marcada(rede, etapa)) return null;
  const inse = rede.gasta_mais_entrega_menos_inse?.[etapa];
  if (inse == null) return null;
  return !!rede.gasta_mais_entrega_menos_declarada?.[etapa] && !!inse;
}

/** #687 (QG-23 da P5): as quatro leituras de sensibilidade da rede marcada (valor null: sem leitura). */
export function leiturasRede(rede, etapa) {
  const b = (v) => (v == null ? null : !!v);
  const esc = idebEscolas(rede, etapa);
  return [
    { id: "declarada", rotulo: "Folha declarada", valor: b(rede?.gasta_mais_entrega_menos_declarada?.[etapa]) },
    { id: "inse", rotulo: "INSE parecido", valor: b(rede?.gasta_mais_entrega_menos_inse?.[etapa]) },
    { id: "anteriores", rotulo: "Edições anteriores", valor: entregaPersistente(rede, etapa) },
    { id: "escolas", rotulo: "IDEB de mais de uma escola", valor: esc == null ? null : esc >= 2 },
  ];
}

/** #687: a quantas leituras a rede resiste (n) entre as que têm resultado (m). */
export function contagemLeituras(rede, etapa) {
  const ls = leiturasRede(rede, etapa).filter((l) => l.valor !== null);
  return { n: ls.filter((l) => l.valor).length, m: ls.length };
}

/** #687: "resiste a 3 de 4" (ou "sem leitura"). */
export function textoContagem(c) {
  return c.m ? `${c.n} de ${c.m}` : "sem leitura";
}

/** #687: as marcadas pela parte das leituras a que resistem; no empate, por N e pela folha por aluno. */
export function ordenarPorLeituras(redes, etapa) {
  const parte = (c) => (c.m ? c.n / c.m : -1);
  return [...(redes ?? [])].map((r) => ({ r, c: contagemLeituras(r, etapa) }))
    .sort((a, b) => parte(b.c) - parte(a.c) || b.c.n - a.c.n || (b.r.folha_por_aluno ?? 0) - (a.r.folha_por_aluno ?? 0))
    .map((x) => x.r);
}

/** #681/#687: o resumo do quadro, antes do método: quem resiste a mais leituras. */
export function textoResumoQuadro(marcadas, etapa, alc, rot) {
  if (!marcadas?.length) return "";
  const n = marcadas.length;
  const base = `${n} ${n === 1 ? "rede marcada" : "redes marcadas"}${alc?.avaliadas ? ` entre as ${int(alc.avaliadas.n)} avaliadas nos ${rot}` : ""}`;
  const cont = ordenarPorLeituras(marcadas, etapa).map((r) => ({ r, c: contagemLeituras(r, etapa) })).filter((x) => x.c.m > 0);
  if (!cont.length) return `${base}.`;
  if (n === 1) return `${base}; resiste a ${textoContagem(cont[0].c)} ${cont[0].c.m === 1 ? "leitura" : "leituras"} de sensibilidade.`;
  const top = cont.filter((x) => x.c.n * cont[0].c.m === cont[0].c.n * x.c.m && x.c.n === cont[0].c.n);
  if (!cont[0].c.n) return `${base}; nenhuma resiste às leituras de sensibilidade.`;
  const mesma = top.every((x) => x.c.m === top[0].c.m);
  const nomes = mesma
    ? `${juntar(top.map((x) => x.r.municipio))} (${textoContagem(top[0].c)})`
    : juntar(top.map((x) => `${x.r.municipio} (${textoContagem(x.c)})`));
  const quatro = cont.filter((x) => x.c.n === 4).length;
  const tail = quatro ? `${quatro} ${quatro === 1 ? "resiste" : "resistem"} às quatro` : "nenhuma às quatro";
  return `${base}; ${top.length === 1 ? "resiste" : "resistem"} a mais leituras: ${nomes}; ${tail}.`;
}

/** #684: "a, b e c". */
const juntar = (xs) => (xs.length <= 1 ? xs.join("") : `${xs.slice(0, -1).join(", ")} e ${xs[xs.length - 1]}`);

/** #684 (QG-22 da P5): a entrega menor é persistente nas edições anteriores do IDEB (null sem 2 edições comparáveis). */
export function entregaPersistente(rede, etapa) {
  const v = rede?.entrega_persistente?.[etapa];
  return v == null ? null : !!v;
}

/** #684: a situação de cada edição anterior ("sim", "não", "sem nota", "sem comparação"). */
function situacaoEdicao(x) {
  if (x.ideb == null) return "sem nota";
  if (x.abaixo == null) return "sem comparação";
  return x.abaixo ? "sim" : "não";
}

/** #684: as edições anteriores da rede no quadro. */
export function textoPersistencia(rede, etapa) {
  const eds = rede?.ideb_anteriores?.[etapa] ?? [];
  if (!eds.length) return "";
  const de = (sit) => eds.filter((x) => situacaoEdicao(x) === sit).map((x) => x.ano);
  const partes = [];
  if (de("sim").length) partes.push(`abaixo do 1º quartil do porte em ${juntar(de("sim"))}`);
  if (de("não").length) partes.push(`acima ou no corte em ${juntar(de("não"))}`);
  if (de("sem nota").length) partes.push(`sem nota em ${juntar(de("sem nota"))}`);
  if (de("sem comparação").length) partes.push(`sem comparação em ${juntar(de("sem comparação"))} (menos de 5 redes do porte com nota)`);
  const p = entregaPersistente(rede, etapa);
  const fim = p == null ? "Poucas edições comparáveis para dizer se persiste." : p ? "Entrega menor persistente." : "Entrega menor não persistente.";
  return `Edições anteriores do IDEB: ${partes.join("; ")}. ${fim}`;
}

/** #684: as edições anteriores na coluna do CSV ("2017 sim; 2019 sim; 2021 sem nota"). */
export function colunaPersistencia(rede, etapa) {
  return (rede?.ideb_anteriores?.[etapa] ?? []).map((x) => `${x.ano} ${situacaoEdicao(x)}`).join("; ");
}

/** #684: a regra da leitura de persistência, no método. */
export function textoRegraPersistencia(c, etapa) {
  const eds = c?.edicoes?.[etapa] ?? [];
  if (!eds.length) return "";
  return `Edições anteriores do IDEB (${juntar(eds)}): o IDEB da rede em cada edição contra o 1º quartil das mesmas redes do porte`
    + ` (com folha no ano, sem as de declaração parcial provável), com o mínimo de ${c.min_redes ?? 5} redes com nota; no corte não conta como abaixo.`
    + ` A entrega menor é persistente quando a rede fica abaixo em todas as edições comparáveis, com ${c.min_edicoes ?? 2} ou mais.`
    + (eds.includes(2021) ? " 2021 foi o ano da pandemia: a participação e a aprovação foram atípicas." : "")
    + " É uma leitura de persistência: a seleção acima não muda.";
}

/** #677: quantas das redes marcadas estão no 1º quartil do INSE da UF. */
export function fraseInseMarcadas(marcadas, criterio) {
  if (!marcadas?.length || criterio?.p25 == null) return "";
  const n = marcadas.filter(inseBaixo).length;
  return `${n} das ${marcadas.length} redes marcadas ${n === 1 ? "está" : "estão"} no 1º quartil do nível socioeconômico (INSE) das redes da UF (até ${idebCorte(criterio.p25)};`
    + ` mediana ${idebCorte(criterio.med)}). O INSE pesa no IDEB: confira antes de concluir que a rede gasta mal.`;
}

/** #683 (QG-21 da P5): de quantas escolas municipais com nota vem o IDEB da rede na etapa (null sem IDEB). */
export function idebEscolas(rede, etapa) {
  return rede?.ideb?.[etapa]?.ideb == null ? null : (rede.ideb[etapa].escolas ?? null);
}

/** #683: a cobertura do IDEB no quadro; com uma escola só, o aviso. */
export function textoIdebEscolas(rede, etapa) {
  const n = idebEscolas(rede, etapa);
  if (n == null) return "";
  return n === 1 ? "IDEB de uma escola: varia muito de uma edição para outra" : `IDEB de ${int(n)} escolas`;
}

/** #916: a variação do IDEB da rede desde a edição anterior, em pontos (null sem a anterior ou com origens diferentes). */
export function idebVariacao(rede, etapa) {
  return rede?.ideb?.[etapa]?.variacao ?? null;
}

/** #916: a célula da variação ("+0,3", "−0,2", "0,0"; "—" sem ela, com o motivo no title). */
export function textoVariacaoIdeb(rede, etapa) {
  const v = idebVariacao(rede, etapa);
  if (v == null) return "—";
  if (v === 0) return "0,0";
  return `${v > 0 ? "+" : "−"}${dec(Math.abs(v))}`;
}

/** #916: por que não há variação. */
export function motivoSemVariacao(rede, etapa) {
  const x = rede?.ideb?.[etapa];
  if (!x || x.ideb == null) return "sem IDEB na edição";
  if (!x.anterior) return "sem IDEB na edição anterior";
  if (x.variacao == null) return "uma edição com o IDEB oficial e a outra com a média das escolas: não se comparam";
  return "";
}

/** #929: de onde veio a variação ({ nota, rendimento, mais, nota_caiu, n, p }; null sem N e P oficiais nas duas edições). */
export function partesVariacao(rede, etapa) {
  const x = rede?.ideb?.[etapa];
  return x?.variacao != null ? x.partes ?? null : null;
}

const sinal2 = (v) => (v === 0 ? "0,00" : `${v > 0 ? "+" : "−"}${Math.abs(v).toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`);
const dec2 = (v) => Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });

/** #929: a linha curta abaixo da variação: "mais pela aprovação", "mais pela nota", com "nota do SAEB caiu" quando o IDEB não caiu e a nota sim. */
export function textoPartesVariacao(rede, etapa) {
  const k = partesVariacao(rede, etapa);
  if (!k || rede.ideb[etapa].variacao === 0) return "";
  const base = k.mais === "rendimento" ? "mais pela aprovação" : "mais pela nota";
  return k.nota_caiu && rede.ideb[etapa].variacao > 0 ? `${base}; a nota caiu` : base;
}

/** #929: a conta, para a dica da célula. */
export function tituloPartesVariacao(rede, etapa) {
  const k = partesVariacao(rede, etapa);
  if (!k) return "";
  return `Na conta do IDEB (N × P), a nota do SAEB mudou o índice em ${sinal2(k.nota)} e o rendimento (a aprovação) em ${sinal2(k.rendimento)}`
    + ` (nota padronizada de ${dec2(k.n[0])} para ${dec2(k.n[1])}; rendimento de ${dec2(k.p[0])} para ${dec2(k.p[1])}).`;
}

/** #916: a frase da UF: quantas redes subiram, ficaram e caíram desde a edição anterior. */
export function fraseVariacaoIdeb(redes, etapa, rot) {
  const vs = (redes ?? []).map((r) => idebVariacao(r, etapa)).filter((v) => v != null);
  if (!vs.length) return "";
  const ant = (redes ?? []).map((r) => r?.ideb?.[etapa]?.anterior?.ano).find((a) => a != null);
  const atual = ant != null ? ant + 2 : null;
  const sub = vs.filter((v) => v > 0).length, cai = vs.filter((v) => v < 0).length, igual = vs.length - sub - cai;
  const n = (k, s, p) => `${int(k)} ${k === 1 ? s : p}`;
  return `${ant != null ? `De ${ant} para ${atual}` : "Desde a edição anterior"}, nos ${rot}: ${n(sub, "rede subiu", "redes subiram")}, `
    + `${n(igual, "ficou igual", "ficaram iguais")} e ${n(cai, "caiu", "caíram")} no IDEB (das ${int(vs.length)} com o IDEB nas duas edições).`
    + partesSubiram(redes, etapa, sub);
}

// #929: das que subiram, quantas subiram mais pela aprovação e quantas com a nota caindo (só as com N e P oficiais).
function partesSubiram(redes, etapa, sub) {
  if (!sub) return "";
  const ks = (redes ?? []).filter((r) => idebVariacao(r, etapa) > 0).map((r) => partesVariacao(r, etapa)).filter(Boolean);
  if (!ks.length) return "";
  const aprov = ks.filter((k) => k.mais === "rendimento").length, caiu = ks.filter((k) => k.nota_caiu).length;
  const das = `Das que subiram${ks.length === sub ? "" : " com a nota e o rendimento do INEP"} (${int(ks.length)})`;
  return ` ${das}, ${int(aprov)} ${aprov === 1 ? "subiu" : "subiram"} mais pela aprovação que pela nota do SAEB, e ${int(caiu)} com a nota caindo.`;
}

/** #915: de onde vem o IDEB da rede: "inep" (o oficial) ou "media_escolas" (onde o INEP não divulga a rede). */
export function idebOrigem(rede, etapa) {
  return rede?.ideb?.[etapa]?.origem ?? null;
}

/** #683: o IDEB na célula da tabela, com o número de escolas ("5,1 · 1 esc.").
 * #915: a média das escolas (sem o IDEB oficial da rede) leva um "*". */
export function textoIdebCelula(rede, etapa) {
  const v = idebDa(rede, etapa);
  if (v == null) return "—";
  const n = idebEscolas(rede, etapa);
  const marca = idebOrigem(rede, etapa) === "media_escolas" ? "*" : "";
  return n == null ? `${dec(v)}${marca}` : `${dec(v)}${marca} · ${int(n)} esc.`;
}

/** #683: quantas das redes marcadas têm o IDEB da etapa de uma escola só. */
export function fraseIdebUmaEscola(marcadas, etapa, rot) {
  if (!marcadas?.length) return "";
  const n = marcadas.filter((r) => idebEscolas(r, etapa) === 1).length;
  if (!n) return "";
  const sujeito = marcadas.length === 1 ? "A rede marcada tem" : `${n} das ${marcadas.length} redes marcadas ${n === 1 ? "tem" : "têm"}`;
  return `${sujeito} o IDEB dos ${rot} de uma escola só. O IDEB de uma escola varia muito de uma edição para outra: confira as edições anteriores antes de concluir que a rede entrega menos.`;
}

/** #654: a diferença do IDEB para a mediana do porte ("+0,3", "−1,1", "0,0"). */
export function vsIdeb(v) {
  if (v == null) return "—";
  const t = Math.abs(v).toLocaleString("pt-BR", { minimumFractionDigits: 1, maximumFractionDigits: 1 });
  return v > 0 ? `+${t}` : v < 0 ? `−${t}` : t;
}

/** #654: o critério da marca em frase. */
export function textoCriterioGasta(etapa, minRedes = 5) {
  const rot = ETAPAS.find((e) => e.id === etapa)?.label.toLowerCase() ?? etapa;
  return `Folha por aluno acima do 3º quartil das redes do mesmo porte na UF e IDEB dos ${rot} abaixo do 1º quartil delas`
    + ` (só em porte com ${minRedes} redes ou mais, sem as de declaração parcial provável).`
    + " Associação não é causa: a parte de educação infantil, o nível socioeconômico dos alunos e a declaração ao SIOPE pesam;"
    + " é um ponto de partida para olhar a rede, não uma conclusão.";
}

/**
 * #654: a tabela da tela para o CSV, na ordem e com os filtros da tela.
 * @param {object} dados a resposta de /api/redes/comparar
 * @param {Array<object>} linhas as redes como estão na tabela
 * @param {string} etapa a etapa do IDEB da marca
 */
export function tabelaComparacao(dados, linhas, etapa) {
  const cabecalho = ["uf", "ano_folha", "codigo_ibge", "municipio", "porte", "matriculas", "variacao_matriculas_pct", "folha_total_declarada", "folha_total_estimada",
    "folha_por_aluno_estimada", "folha_por_aluno_declarada", "meses_estimados", "peso_estimativa_pct",
    "folha_vs_mediana_porte_pct", "mediana_porte", "fundeb_parte_70_estimada_pct", "fundeb_parte_70_declarada_pct", "abaixo_piso", "abaixo_piso_base", "abaixo_piso_pct",
    "ideb_anos_iniciais", "ideb_escolas_anos_iniciais", "ideb_anos_finais", "ideb_escolas_anos_finais", "ideb_origem_anos_iniciais", "ideb_origem_anos_finais",
    "ideb_anterior_ano", "ideb_anterior_anos_iniciais", "ideb_variacao_anos_iniciais", "ideb_anterior_anos_finais", "ideb_variacao_anos_finais",
    "ideb_variacao_parte_nota_anos_iniciais", "ideb_variacao_parte_rendimento_anos_iniciais", "ideb_variacao_parte_nota_anos_finais", "ideb_variacao_parte_rendimento_anos_finais", `ideb_vs_mediana_porte_${etapa}`, `gasta_mais_entrega_menos_${etapa}`,
    `marcada_tambem_declarada_${etapa}`, `excluida_pela_estimativa_${etapa}`, "estimativa_fragil",
    `fora_da_avaliacao_${etapa}`, "escolas_sem_folha", "matriculas_sem_folha_pct", "inse_rede", "inse_escolas_com", "inse_escolas", "inse_1o_quartil_uf", `marcada_inse_parecido_${etapa}`, `resiste_declarada_e_inse_${etapa}`, `ideb_anteriores_${etapa}`, `entrega_persistente_${etapa}`, `leituras_resiste_${etapa}`, "porte_redes_folha", `porte_redes_ideb_${etapa}`, "corte_folha_p75_estimada", "corte_folha_p75_declarada", `corte_ideb_p25_${etapa}`,
    "declaracao_parcial_provavel", "meses_por_escola", "avisos", "data_carga", "sha256_planilha"];
  const out = (linhas ?? []).map((r) => [
    dados?.uf, dados?.ano, r.codigo_ibge, r.municipio, r.porte, r.matriculas, r.variacao_matriculas?.pct ?? null, r.folha_total, r.folha_total_estimada ?? r.folha_total,
    r.folha_por_aluno, r.folha_por_aluno_declarada ?? r.folha_por_aluno, (r.meses_estimados ?? []).map((m) => MESES[m - 1]).join(", "), r.peso_estimativa ?? null,
    r.vs_mediana_porte, r.mediana_porte, r.fundeb_parte_70, r.fundeb_parte_70_declarada ?? r.fundeb_parte_70, r.abaixo_piso, r.piso_base, r.abaixo_piso_pct,
    idebDa(r, "anos_iniciais"), idebEscolas(r, "anos_iniciais"), idebDa(r, "anos_finais"), idebEscolas(r, "anos_finais"),   // #683
    idebOrigem(r, "anos_iniciais"), idebOrigem(r, "anos_finais"),   // #915
    r.ideb?.anos_iniciais?.anterior?.ano ?? r.ideb?.anos_finais?.anterior?.ano ?? null,   // #916
    r.ideb?.anos_iniciais?.anterior?.ideb ?? null, idebVariacao(r, "anos_iniciais"),
    r.ideb?.anos_finais?.anterior?.ideb ?? null, idebVariacao(r, "anos_finais"),
    partesVariacao(r, "anos_iniciais")?.nota ?? null, partesVariacao(r, "anos_iniciais")?.rendimento ?? null,   // #929
    partesVariacao(r, "anos_finais")?.nota ?? null, partesVariacao(r, "anos_finais")?.rendimento ?? null,
    r.ideb_vs_mediana_porte?.[etapa] ?? null,
    marcada(r, etapa) ? "sim" : "não",
    marcada(r, etapa) ? (r.gasta_mais_entrega_menos_declarada?.[etapa] ? "sim" : "não") : "",
    excluidaPelaEstimativa(r, etapa) ? "sim" : "não", fragil(r) ? "sim" : "não",
    // #672 (QG-16 da P5): o motivo de ficar fora da avaliação
    ((m) => (m ? MOTIVOS_FORA[m](dados?.criterio_gasta?.min_redes ?? 5, ETAPAS.find((e) => e.id === etapa)?.label.toLowerCase() ?? etapa) : ""))(foraDaAvaliacao(r, dados?.criterio_gasta, etapa)),
    r.escolas_sem_folha?.n ?? null, r.escolas_sem_folha?.pct ?? null,   // #675
    r.inse?.media ?? null, r.inse?.escolas_com ?? null, r.inse?.escolas ?? null, r.inse?.media == null ? "" : (r.inse.baixo ? "sim" : "não"),   // #677
    r.gasta_mais_entrega_menos_inse?.[etapa] == null ? "" : (r.gasta_mais_entrega_menos_inse[etapa] ? "sim" : "não"),   // #679
    ((v) => (v == null ? "" : v ? "sim" : "não"))(resisteDuas(r, etapa)),   // #681
    colunaPersistencia(r, etapa), ((v) => (v == null ? "" : v ? "sim" : "não"))(entregaPersistente(r, etapa)),   // #684
    marcada(r, etapa) ? textoContagem(contagemLeituras(r, etapa)) : "",   // #687
    // #671 (QG-15 da P5): os cortes do porte da rede na etapa
    ...((c) => c ? [c.n_folha, c.n_ideb, c.folha_p75, c.folha_p75_declarada, c.ideb_p25] : [null, null, null, null, null])(cortesPorte(dados?.criterio_gasta, r.porte, etapa)),
    parcial(r) ? "sim" : "não", r.meses, avisos(r, etapa).join("; "), r.data_carga, r.sha256_planilha ?? "",
  ]);
  return { cabecalho, linhas: out };
}

/** #654: o nome do arquivo do CSV. */
export function nomeCsvComparacao(dados, porte = null) {
  return `comparar-redes-${dados?.uf ?? "UF"}-${dados?.ano ?? ""}${porte ? `-${porte}` : ""}.csv`;
}
