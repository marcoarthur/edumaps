// #1064: os tiles fictícios do fundo do mapa. Roda com `node --test e2e/demo/lib/`.
import { test } from "node:test";
import assert from "node:assert/strict";
import { tileDaUrl, svgDoTile } from "./tiles.js";

test("só as URLs de tile do OSM viram tile", () => {
  assert.deepEqual(tileDaUrl("https://a.tile.openstreetmap.org/16/21321/32123.png"), { z: 16, x: 21321, y: 32123 });
  assert.deepEqual(tileDaUrl("https://tile.openstreetmap.org/3/1/2.png"), { z: 3, x: 1, y: 2 });
  assert.equal(tileDaUrl("https://exemplo.test/16/1/2.png"), null);
  assert.equal(tileDaUrl("https://a.tile.openstreetmap.org/robots.txt"), null);
  assert.equal(tileDaUrl("não é url"), null);
});

test("o tile é um SVG de 256 px, determinístico", () => {
  const t = { z: 16, x: 21321, y: 32123 };
  const s = svgDoTile(t);
  assert.match(s, /^<svg [^>]*width="256" height="256"/);
  assert.equal(s, svgDoTile(t), "o mesmo tile, o mesmo desenho");
  assert.notEqual(s, svgDoTile({ ...t, x: t.x + 1 }), "o vizinho é outro desenho");
  assert.match(s, /<line /, "com ruas");
});

test("as ruas continuam de um tile para o vizinho", () => {
  // a rua horizontal na mesma altura nos dois tiles lado a lado
  const ys = (s) => [...s.matchAll(/<line x1="0" y1="([\d.-]+)"/g)].map((m) => m[1]).sort().join(",");
  const a = svgDoTile({ z: 16, x: 100, y: 200 });
  const b = svgDoTile({ z: 16, x: 101, y: 200 });
  assert.equal(ys(a), ys(b));
});

test("zoom baixo: só o fundo", () => {
  assert.doesNotMatch(svgDoTile({ z: 5, x: 10, y: 15 }), /<line /);
});
