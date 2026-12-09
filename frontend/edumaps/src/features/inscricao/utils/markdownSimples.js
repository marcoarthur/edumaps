// src/features/inscricao/utils/markdownSimples.js
//
// Converte o "markdown simples" do texto de consentimento (issue #214) numa
// árvore de blocos que o Svelte renderiza com elementos próprios — nunca com
// {@html}. Suporta: parágrafos (separados por linha em branco), títulos (#),
// listas (`- `, `* `, `1. `), **negrito**, tabelas (GFM: cabeçalho, linha
// `|---|` e linhas; o Assistente do Censo responde com elas) e os escapes
// `\*`, `\_`, `\|`, `\#`, `\\`. Todo o resto vira texto puro, inclusive
// HTML (escapado pelo próprio Svelte ao renderizar texto).

/**
 * @typedef {{texto: string, negrito: boolean}} Trecho
 * @typedef {{tipo: "p"|"h", trechos: Trecho[]} | {tipo: "ul"|"ol", itens: Trecho[][]}
 *   | {tipo: "table", cabecalho: Trecho[][], alinhamentos: (string|null)[], linhas: Trecho[][][]}} Bloco
 */

// Escapes do markdown: o caractere escapado vira um marcador da área de uso
// privado do Unicode durante a análise (para não abrir negrito nem separar
// célula) e volta a ser o caractere no texto final.
const ESCAPAVEIS = "\\*_|#`";
const MARCA = 0xe000;
const proteger = (linha) =>
  linha.replace(/\\([\\*_|#`])/g, (_, c) => String.fromCharCode(MARCA + ESCAPAVEIS.indexOf(c)));
const restaurar = (texto) =>
  texto.replace(/[\ue000-\ue005]/g, (c) => ESCAPAVEIS[c.charCodeAt(0) - MARCA]);

/** Divide uma linha em trechos normais e em **negrito**. @returns {Trecho[]} */
export function trechos(bruta) {
  const linha = proteger(bruta);
  const out = [];
  const re = /\*\*(.+?)\*\*/g;
  let ultimo = 0;
  let m;
  while ((m = re.exec(linha)) !== null) {
    if (m.index > ultimo) out.push({ texto: linha.slice(ultimo, m.index), negrito: false });
    out.push({ texto: m[1], negrito: true });
    ultimo = m.index + m[0].length;
  }
  if (ultimo < linha.length) out.push({ texto: linha.slice(ultimo), negrito: false });
  return out.map((t) => ({ ...t, texto: restaurar(t.texto) }));
}

// Tabela GFM: a linha separadora (`|---|:--:|`) e as células de uma linha.
const SEPARADOR = /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?$/;
const temBarra = (linha) => proteger(linha).includes("|");
/** As células de uma linha de tabela, já protegidas. @returns {string[]} */
function celulas(linha) {
  let l = proteger(linha.trim());
  if (l.startsWith("|")) l = l.slice(1);
  if (l.endsWith("|")) l = l.slice(0, -1);
  // protegidas: o trechos() restaura (um \\* não vira negrito na célula)
  return l.split("|").map((c) => c.trim());
}
const alinhamento = (c) => {
  const e = c.startsWith(":"), d = c.endsWith(":");
  return e && d ? "center" : d ? "right" : e ? "left" : null;
};

const ITEM_UL = /^\s*[-*]\s+(.*)$/;
const ITEM_OL = /^\s*\d+[.)]\s+(.*)$/;
const TITULO = /^\s*#{1,6}\s+(.*)$/;

/** @param {string} texto @returns {Bloco[]} */
export function markdownSimples(texto) {
  const blocos = [];
  let paragrafo = [];
  let lista = null;

  const fecharParagrafo = () => {
    if (paragrafo.length) blocos.push({ tipo: "p", trechos: trechos(paragrafo.join(" ")) });
    paragrafo = [];
  };
  const fecharLista = () => {
    if (lista) blocos.push(lista);
    lista = null;
  };

  const linhas = String(texto ?? "").replace(/\r\n?/g, "\n").split("\n");
  for (let i = 0; i < linhas.length; i++) {
    const linha = linhas[i].trim();
    // tabela: uma linha com "|" seguida da linha separadora
    if (linha && temBarra(linha) && SEPARADOR.test((linhas[i + 1] ?? "").trim())) {
      fecharParagrafo();
      fecharLista();
      const cab = celulas(linha);
      const al = celulas(linhas[i + 1].trim()).map(alinhamento);
      const corpo = [];
      i += 2;
      while (i < linhas.length && linhas[i].trim() && temBarra(linhas[i].trim())) {
        const c = celulas(linhas[i]);
        corpo.push(cab.map((_, k) => trechos(c[k] ?? "")));
        i++;
      }
      i--;
      blocos.push({ tipo: "table", cabecalho: cab.map((c) => trechos(c)), alinhamentos: cab.map((_, k) => al[k] ?? null), linhas: corpo });
      continue;
    }
    if (!linha) {
      fecharParagrafo();
      fecharLista();
      continue;
    }
    const ul = linha.match(ITEM_UL);
    const ol = ul ? null : linha.match(ITEM_OL);
    if (ul || ol) {
      fecharParagrafo();
      const tipo = ul ? "ul" : "ol";
      if (lista && lista.tipo !== tipo) fecharLista();
      if (!lista) lista = { tipo, itens: [] };
      lista.itens.push(trechos((ul ?? ol)[1]));
      continue;
    }
    const h = linha.match(TITULO);
    if (h) {
      fecharParagrafo();
      fecharLista();
      blocos.push({ tipo: "h", trechos: trechos(h[1]) });
      continue;
    }
    fecharLista();
    paragrafo.push(linha);
  }
  fecharParagrafo();
  fecharLista();
  return blocos;
}
