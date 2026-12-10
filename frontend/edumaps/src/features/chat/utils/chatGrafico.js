// src/features/chat/utils/chatGrafico.js
//
// Converte o `chart` do Assistente do Censo (#224) para o formato dos
// wrappers Carbon ({group, key, value}). O R (`chat_chart_plotly_json`, em
// analysis/edumapsr/R/chat-plotly.R) devolve uma spec estilo Plotly:
//
//   barra: {data: [{x: [...], y: [...], type: "bar"}], layout}
//   linha: {data: [{x: [...], y: [...], type: "scatter", mode: "lines+markers"}], layout}
//   pizza: {data: [{labels: [...], values: [...], type: "pie"}], layout}
//   dispersao (#832): {data: [{x: [...], y: [...], text: [...]?, type: "scatter", mode: "markers"}], layout}
//   layout: {title: {text}, xaxis: {title}, yaxis: {title}}
//
// O Plumber pode serializar escalares como arrays de 1 elemento (e vetores de
// 1 elemento como escalares); os dois casos são aceitos. Qualquer formato
// irreconhecível devolve null — a mensagem segue sem gráfico.

/** Valor escalar: desembrulha array de 1 elemento. */
function escalar(v) {
  return Array.isArray(v) && v.length === 1 ? v[0] : v;
}

/** Lista: escalar vira lista de 1; null/undefined vira []. */
function lista(v) {
  if (Array.isArray(v)) return v;
  return v === null || v === undefined ? [] : [v];
}

/** Texto de um título Plotly ({text} ou string). */
function texto(v) {
  const t = escalar(v);
  if (t && typeof t === "object") return texto(t.text);
  return typeof t === "string" || typeof t === "number" ? String(t) : "";
}

function numero(v) {
  if (v === null || v === undefined || v === "") return null;
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

/**
 * Spec normalizada do gráfico do chat, ou null se o formato não for
 * reconhecível ou não houver nenhum ponto numérico.
 *
 * @param {unknown} chart
 * @returns {null | {tipo: "barra"|"linha"|"pizza", titulo: string, xRotulo: string,
 *   yRotulo: string, pontos: Array<{key: string, value: number}>}
 *   | {tipo: "dispersao", titulo: string, xRotulo: string, yRotulo: string,
 *   pontos: Array<{key: string, x: number, y: number}>, r: number|null}}
 */
export function graficoDoChat(chart) {
  if (!chart || typeof chart !== "object" || Array.isArray(chart)) return null;
  const traco = lista(chart.data)[0];
  if (!traco || typeof traco !== "object") return null;

  const type = escalar(traco.type);
  const layout = chart.layout && typeof chart.layout === "object" ? chart.layout : {};
  if (type === "scatter" && escalar(traco.mode) === "markers") return dispersao(traco, layout);
  let tipo;
  let chaves;
  let valores;
  if (type === "bar" || type === "scatter") {
    tipo = type === "bar" ? "barra" : "linha";
    chaves = lista(traco.x);
    valores = lista(traco.y);
  } else if (type === "pie") {
    tipo = "pizza";
    chaves = lista(traco.labels);
    valores = lista(traco.values);
  } else {
    return null;
  }

  const pontos = [];
  chaves.forEach((k, i) => {
    const value = numero(valores[i]);
    if (value === null || k === null || k === undefined) return;
    pontos.push({ key: String(k), value });
  });
  if (pontos.length === 0) return null;

  return {
    tipo,
    titulo: texto(layout.title),
    xRotulo: texto(layout.xaxis?.title),
    yRotulo: texto(layout.yaxis?.title),
    pontos,
  };
}

/** A dispersão: os pontos com x e y numéricos e o nome (o `text`) ou o número do ponto. */
function dispersao(traco, layout) {
  const xs = lista(traco.x);
  const ys = lista(traco.y);
  const nomes = lista(traco.text);
  const pontos = [];
  xs.forEach((xv, i) => {
    const x = numero(xv);
    const y = numero(ys[i]);
    if (x === null || y === null) return;
    const nome = nomes[i];
    pontos.push({ key: nome === null || nome === undefined || nome === "" ? `Ponto ${i + 1}` : String(nome), x, y });
  });
  if (pontos.length === 0) return null;
  return {
    tipo: "dispersao",
    titulo: texto(layout.title),
    xRotulo: texto(layout.xaxis?.title),
    yRotulo: texto(layout.yaxis?.title),
    pontos,
    r: pearson(pontos),
  };
}

/** O r de Pearson dos pontos; null com menos de 3 ou sem variação. */
export function pearson(pontos) {
  const n = pontos.length;
  if (n < 3) return null;
  const mx = pontos.reduce((s, p) => s + p.x, 0) / n;
  const my = pontos.reduce((s, p) => s + p.y, 0) / n;
  let sxy = 0, sxx = 0, syy = 0;
  for (const p of pontos) {
    sxy += (p.x - mx) * (p.y - my);
    sxx += (p.x - mx) ** 2;
    syy += (p.y - my) ** 2;
  }
  if (sxx === 0 || syy === 0) return null;
  return sxy / Math.sqrt(sxx * syy);
}

/** Linhas no formato dos wrappers Carbon. */
export function linhasGrafico(spec) {
  const group = spec.yRotulo || spec.titulo || "Valor";
  if (spec.tipo === "dispersao") return spec.pontos.map((p) => ({ group, nome: p.key, x: p.x, y: p.y }));
  return spec.pontos.map((p) => ({ group: spec.tipo === "pizza" ? p.key : group, key: p.key, value: p.value }));
}

const NOME_TIPO = { barra: "Gráfico de barras", linha: "Gráfico de linhas", pizza: "Gráfico de pizza", dispersao: "Gráfico de dispersão" };
const MAX_PONTOS_DESCRICAO = 20;

/** O r em texto (duas casas, vírgula decimal). */
export function textoR(r) {
  return r === null || r === undefined ? "" : r.toLocaleString("pt-BR", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

/** Descrição em texto do gráfico, para leitores de tela. */
export function descricaoGraficoChat(spec) {
  const fmt = (v) => v.toLocaleString("pt-BR");
  const titulo = spec.titulo ? ` "${spec.titulo}"` : "";
  const por = spec.xRotulo ? ` por ${spec.xRotulo}` : "";
  if (spec.tipo === "dispersao") {
    const eixos = spec.yRotulo && spec.xRotulo ? ` ${spec.yRotulo} contra ${spec.xRotulo}` : "";
    const r = spec.r === null ? "" : ` r de Pearson = ${textoR(spec.r)} (associação, não causa).`;
    const mostra = spec.pontos.slice(0, MAX_PONTOS_DESCRICAO).map((p) => `${p.key}: ${fmt(p.x)}; ${fmt(p.y)}`).join(" | ");
    const resto = spec.pontos.length > MAX_PONTOS_DESCRICAO ? ` E mais ${spec.pontos.length - MAX_PONTOS_DESCRICAO} pontos na tabela.` : "";
    return `${NOME_TIPO.dispersao}${titulo}:${eixos}, ${spec.pontos.length} pontos.${r} ${mostra}.${resto}`;
  }
  const valores = spec.pontos.map((p) => `${p.key}: ${fmt(p.value)}`).join("; ");
  return `${NOME_TIPO[spec.tipo]}${titulo}${por}. ${valores}.`;
}
