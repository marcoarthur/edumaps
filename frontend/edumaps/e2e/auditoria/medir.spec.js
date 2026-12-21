// e2e/auditoria/medir.spec.js — a auditoria de telas como verificação (#1015).
//
// Mede cada página de paginas.json em desktop (1366×768) e celular
// (390×844): a altura em telas, os títulos, os campos, os links e se a
// página transborda na largura. Falha quando a página passa do teto de
// telas dela ou transborda: é o que segura a "página-depósito" (cada
// funcionalidade nova ganhando uma seção no fim da página que já existia).
// O diagnóstico de origem está em docs/design/2026-12-18-revisao-ux-por-publico.md.
//
// Saída em AUD_SAIDA (padrão e2e-demo-output/auditoria-versionada):
// medidas.jsonl e um PNG por página e tela.
import { test, expect } from "@playwright/test";
import fs from "node:fs";
import path from "node:path";

const AQUI = path.dirname(new URL(import.meta.url).pathname);
const PAGINAS = JSON.parse(fs.readFileSync(process.env.AUD_PAGINAS ?? path.join(AQUI, "paginas.json"), "utf8"));
const SEED = process.env.AUD_SEED ? JSON.parse(fs.readFileSync(process.env.AUD_SEED, "utf8")) : null;
const SAIDA = process.env.AUD_SAIDA ?? path.join(AQUI, "../../e2e-demo-output/auditoria-versionada");
const SO = process.env.AUD_SO ? new Set(process.env.AUD_SO.split(",")) : null;
const TELAS = [["desktop", 1366, 768], ["celular", 390, 844]];

const medir = () => {
  const vh = innerHeight, vw = innerWidth;
  const H = document.documentElement.scrollHeight;
  const raiz = document.querySelector("main") || document.body;
  const vis = (e) => { const r = e.getBoundingClientRect(); return r.width > 0 && r.height > 0; };
  const y = (e) => Math.round(e.getBoundingClientRect().top + scrollY);
  const titulos = [...raiz.querySelectorAll("h1,h2,h3")].filter(vis)
    .map((e) => ({ n: +e.tagName[1], t: e.innerText.trim().replace(/\s+/g, " ").slice(0, 90), tela: +(y(e) / vh).toFixed(1) }));
  const conta = (s) => [...raiz.querySelectorAll(s)].filter(vis).length;
  return {
    telas: +(H / vh).toFixed(1),
    altura: H,
    transborda: document.documentElement.scrollWidth > vw + 2,
    palavras: raiz.innerText.split(/\s+/).filter(Boolean).length,
    titulos,
    n_titulos: titulos.length,
    links: conta("a"),
    campos: conta("input,select,textarea"),
    carregando: /Carregando/.test(raiz.innerText),
    // a página que abriu com erro da API não foi medida (a 1ª versão contava
    // "Erro 504" como página de 1 tela)
    erro: (raiz.innerText.match(/Erro \d{3}|Não foi possível carregar[^.]*/) ?? [null])[0],
  };
};

fs.mkdirSync(path.join(SAIDA, "png"), { recursive: true });

for (const pg of PAGINAS) {
  if (SO && !SO.has(pg.id)) continue;
  if (pg.papel && !SEED) continue;   // páginas de conta só com o seed (run.sh --local)
  for (const [tela, w, h] of TELAS) {
    test(`${pg.id} ${tela}`, async ({ page }) => {
      test.setTimeout(300_000);
      await page.setViewportSize({ width: w, height: h });
      if (pg.papel) {
        await page.goto("/");
        const tk = pg.papel === "gestor" ? (SEED.token_gestor ?? SEED.token) : SEED.token;
        await page.evaluate(([t, p]) => {
          localStorage.setItem("edumaps_gestor_token", t);
          localStorage.setItem("edumaps_sessao_papel", p);
        }, [tk, pg.papel]);
      }
      const url = pg.url.replace("{inep}", SEED?.inep ?? "").replace("{ano}", String(new Date().getFullYear()));
      await page.goto(url, { waitUntil: "domcontentloaded" });
      await page.waitForLoadState("networkidle", { timeout: 60_000 }).catch(() => {});
      // a página só é medida depois de carregar (a 1ª passada mediu /municipio/dinheiro no "Carregando…")
      await page.waitForFunction(() => !/Carregando/.test((document.querySelector("main") || document.body).innerText), null,
        { timeout: 180_000 }).catch(() => {});
      await page.waitForTimeout(1500);
      const m = await page.evaluate(medir);
      fs.appendFileSync(path.join(SAIDA, "medidas.jsonl"), JSON.stringify({ id: pg.id, url, tela, teto: pg.teto?.[tela] ?? null, ...m }) + "\n");
      await page.screenshot({ path: path.join(SAIDA, "png", `${pg.id}-${tela}.png`), fullPage: true, timeout: 60_000 }).catch(() => {});

      // `pendente`: a página tem um problema conhecido fora do layout (o motivo
      // está no paginas.json); é medida e registrada, sem reprovar
      if (pg.pendente) {
        test.info().annotations.push({ type: "pendente", description: pg.pendente });
        return;
      }
      expect(m.erro, `${pg.id} (${tela}) abriu com erro: ${m.erro}`).toBeNull();
      expect(m.carregando, `${pg.id} (${tela}) ainda dizia "Carregando" ao medir`).toBe(false);
      expect(m.transborda, `${pg.id} (${tela}) transborda na largura`).toBe(false);
      if (pg.teto?.[tela] != null) {
        expect(m.telas, `${pg.id} (${tela}) tem ${m.telas} telas; o teto é ${pg.teto[tela]}`).toBeLessThanOrEqual(pg.teto[tela]);
      }
    });
  }
}
