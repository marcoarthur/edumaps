// e2e/demo/lib/tiles.js
//
// #1064: o mapa de fundo dos vídeos. O demo não sai para a rede (nem para os
// servidores de tiles do OpenStreetMap, cuja política proíbe baixar em massa),
// e o mapa ficava cinza. Em vez de baixar tiles, a fixture responde ao pedido
// de cada tile com um SVG desenhado aqui: um bairro fictício (quadras, ruas,
// avenidas, praças e um córrego), com as cores do mapa padrão do OSM.
//
// O desenho sai de coordenadas globais (pixels de Web Mercator no zoom 16),
// por isso as ruas continuam de um tile para o vizinho e entre os zooms. Nada
// aqui é um lugar real.

const TAM = 256;
const Z_BASE = 16;
const QUADRA = 150; // px no zoom 16 (~130 m perto do equador)
const COR = { terra: "#f2efe9", praca: "#c8facc", agua: "#aad3df", rua: "#ffffff", borda: "#d6d1c8", avenida: "#f7fabf" };

/** URL de tile do OSM → {z, x, y}, ou null. */
export function tileDaUrl(url) {
  let u;
  try {
    u = new URL(url);
  } catch {
    return null;
  }
  if (!/(^|\.)tile\.openstreetmap\.org$/.test(u.hostname)) return null;
  const m = u.pathname.match(/^\/(\d+)\/(\d+)\/(\d+)\.png$/);
  return m ? { z: Number(m[1]), x: Number(m[2]), y: Number(m[3]) } : null;
}

// inteiro → [0, 1), determinístico
function ruido(i, j = 0) {
  let h = Math.imul(i | 0, 374761393) ^ Math.imul(j | 0, 668265263);
  h = Math.imul(h ^ (h >>> 13), 1274126177);
  return ((h ^ (h >>> 16)) >>> 0) / 4294967296;
}

// a posição da k-ésima rua (em px do zoom 16), com um desvio para não ser um
// tabuleiro perfeito
const linha = (k, eixo) => k * QUADRA + (ruido(k, eixo) - 0.5) * QUADRA * 0.3;

/** O SVG do tile {z, x, y}: string. */
export function svgDoTile({ z, x, y }) {
  const esc = 2 ** (z - Z_BASE); // px do zoom z por px do zoom 16
  const x0 = (x * TAM) / esc;
  const y0 = (y * TAM) / esc;
  const lado = TAM / esc;
  const px = (v, o) => ((v - o) * esc).toFixed(1);
  const partes = [`<rect width="${TAM}" height="${TAM}" fill="${COR.terra}"/>`];

  if (z >= 13) {
    const kx0 = Math.floor(x0 / QUADRA) - 1;
    const kx1 = Math.ceil((x0 + lado) / QUADRA) + 1;
    const ky0 = Math.floor(y0 / QUADRA) - 1;
    const ky1 = Math.ceil((y0 + lado) / QUADRA) + 1;

    // as praças: algumas quadras inteiras
    for (let i = kx0; i < kx1; i++) {
      for (let j = ky0; j < ky1; j++) {
        if (ruido(i, j + 7919) < 0.08) {
          const a = linha(i, 1), b = linha(i + 1, 1), c = linha(j, 2), d = linha(j + 1, 2);
          partes.push(`<rect x="${px(a, x0)}" y="${px(c, y0)}" width="${((b - a) * esc).toFixed(1)}" height="${((d - c) * esc).toFixed(1)}" fill="${COR.praca}"/>`);
        }
      }
    }

    // o córrego: uma curva que atravessa o bairro
    const pts = [];
    for (let i = 0; i <= 16; i++) {
      const gx = x0 - lado * 0.1 + (lado * 1.2 * i) / 16;
      const gy = Math.round(y0 / (QUADRA * 9)) * QUADRA * 9 + QUADRA * 1.5 * Math.sin(gx / (QUADRA * 3));
      pts.push(`${px(gx, x0)},${px(gy, y0)}`);
    }
    partes.push(`<polyline points="${pts.join(" ")}" fill="none" stroke="${COR.agua}" stroke-width="${Math.max(2, 14 * esc).toFixed(1)}" stroke-linecap="round"/>`);

    // as ruas (a cada 5, uma avenida mais larga), com a borda cinza
    const larg = (k) => (k % 5 === 0 ? 16 : 9) * esc;
    const ruas = [];
    for (let k = kx0; k < kx1; k++) ruas.push({ v: true, p: px(linha(k, 1), x0), w: larg(k), av: k % 5 === 0 });
    for (let k = ky0; k < ky1; k++) ruas.push({ v: false, p: px(linha(k, 2), y0), w: larg(k), av: k % 5 === 0 });
    const traco = (r, w, cor) =>
      r.v
        ? `<line x1="${r.p}" y1="0" x2="${r.p}" y2="${TAM}" stroke="${cor}" stroke-width="${w.toFixed(1)}"/>`
        : `<line x1="0" y1="${r.p}" x2="${TAM}" y2="${r.p}" stroke="${cor}" stroke-width="${w.toFixed(1)}"/>`;
    for (const r of ruas) partes.push(traco(r, r.w + Math.max(1, 2 * esc), COR.borda));
    for (const r of ruas) partes.push(traco(r, r.w, r.av ? COR.avenida : COR.rua));
  }

  return `<svg xmlns="http://www.w3.org/2000/svg" width="${TAM}" height="${TAM}" viewBox="0 0 ${TAM} ${TAM}">${partes.join("")}</svg>`;
}
