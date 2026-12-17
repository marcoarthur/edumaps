// e2e/demo/lib/demo.js
//
// A fixture `demo` dos vídeos de demonstração (#974). Cada demo é um teste do
// Playwright dividido em cenas; a fixture:
//   * marca o início de cada cena pelo relógio do teste (o tempo do vídeo),
//     para os capítulos do roteiro;
//   * mostra o nome da cena num rótulo na tela e um anel no alvo antes de
//     cada clique (o vídeo é sem áudio e o gravador não mostra o cursor);
//   * pausa entre os passos (DEMO_PAUSA, em ms) e rola a página com suavidade;
//   * bloqueia toda requisição fora de 127.0.0.1/localhost (sem rede externa);
//   * no fim grava, em e2e-demo-output/<demo>/, o video.webm, o
//     metadata.json e o script.md.
import { test as base, expect } from "@playwright/test";
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const AQUI = path.dirname(fileURLToPath(import.meta.url));
export const SAIDA = path.resolve(AQUI, "../../../e2e-demo-output");
const PAUSA = Number(process.env.DEMO_PAUSA || 1000);
const LOCAIS = new Set(["127.0.0.1", "localhost", "[::1]"]);

function lerSeed() {
  const f = process.env.DEMO_SEED || path.join(SAIDA, ".seed.json");
  if (!fs.existsSync(f)) throw new Error(`seed ausente (${f}): rode pelo e2e/demo/run.sh`);
  return JSON.parse(fs.readFileSync(f, "utf8"));
}

/** mm:ss a partir de milissegundos. */
export function relogio(ms) {
  const s = Math.max(0, Math.round(ms / 1000));
  return `${String(Math.floor(s / 60)).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
}

// O rótulo da cena e o anel do clique. Funções autocontidas: o Playwright as
// serializa para a página (o estilo é reaplicado a cada navegação).
function pintarRotulo(html) {
  if (!document.getElementById("demo-estilo")) {
    const st = document.createElement("style");
    st.id = "demo-estilo";
    st.textContent = `
      #demo-rotulo { position: fixed; left: 16px; bottom: 16px; z-index: 2147483647; max-width: 70vw;
        background: rgba(17,24,39,.88); color: #fff; font: 600 15px/1.35 system-ui, sans-serif;
        padding: 8px 14px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,.25); pointer-events: none; }
      #demo-rotulo small { display: block; font-weight: 400; font-size: 13px; opacity: .85; }
      .demo-anel { position: fixed; z-index: 2147483646; pointer-events: none; border: 3px solid #f59e0b;
        border-radius: 10px; box-shadow: 0 0 0 4px rgba(245,158,11,.25); }`;
    document.head.appendChild(st);
  }
  let el = document.getElementById("demo-rotulo");
  if (!el) {
    el = document.createElement("div");
    el.id = "demo-rotulo";
    document.body.appendChild(el);
  }
  el.innerHTML = html;
}

function pintarAnel(b) {
  const d = document.createElement("div");
  d.className = "demo-anel";
  Object.assign(d.style, { left: `${b.x - 6}px`, top: `${b.y - 6}px`, width: `${b.width + 12}px`, height: `${b.height + 12}px` });
  document.body.appendChild(d);
}

class Demo {
  constructor(page, testInfo, seed) {
    this.page = page;
    this.testInfo = testInfo;
    this.seed = seed;
    this.t0 = Date.now();
    this.cenas = [];
    this.info = null;
    this.externos = new Set();
    this.texto = "";
  }

  agora() {
    return Date.now() - this.t0;
  }

  /** Título (até 80), descrição (até 300), funcionalidade e públicos do vídeo. */
  meta({ titulo, descricao, funcionalidade, publicos }) {
    if (!titulo || titulo.length > 80) throw new Error("título do vídeo: 1 a 80 caracteres");
    if (!descricao || descricao.length > 300) throw new Error("descrição do vídeo: 1 a 300 caracteres");
    this.info = { titulo, descricao, funcionalidade, publicos };
  }

  /** Começa uma cena: marca o tempo e mostra o título no rótulo. */
  async cena(titulo, legenda = "") {
    this.cenas.push({ titulo, legenda, inicio_ms: this.agora(), acoes: [], notas: [] });
    this.texto = legenda ? `${titulo}<small>${legenda}</small>` : titulo;
    await this.#rotulo();
    await this.pausa();
  }

  /** Uma ação em linguagem natural, para o roteiro. */
  acao(texto) {
    this.#atual().acoes.push({ t_ms: this.agora(), texto });
  }

  /** Observação para quem edita (ex.: destacar o selo). */
  nota(texto) {
    this.#atual().notas.push(texto);
  }

  async pausa(fator = 1) {
    await this.page.waitForTimeout(Math.round(PAUSA * fator));
  }

  async ir(url, texto) {
    await this.page.goto(url);
    await this.page.waitForLoadState("networkidle");
    await this.#rotulo();
    if (texto) this.acao(texto);
    await this.pausa();
  }

  /** Rola até o elemento com suavidade e espera ele parar. */
  async rolar(alvo) {
    await alvo.waitFor({ state: "visible" });
    await alvo.evaluate((el) => el.scrollIntoView({ behavior: "smooth", block: "center" }));
    await this.page.waitForTimeout(700);
  }

  /** Anel no alvo, sem clicar: para o espectador ler. */
  async destacar(alvo, texto, fator = 2) {
    await this.rolar(alvo);
    await this.#anel(alvo, true);
    if (texto) this.acao(texto);
    await this.pausa(fator);
    await this.#anel(alvo, false);
  }

  async clicar(alvo, texto) {
    await this.rolar(alvo);
    await expect(alvo).toBeEnabled();
    await this.#anel(alvo, true);
    await this.pausa(0.8);
    await alvo.click();
    await this.#anel(alvo, false);
    if (texto) this.acao(texto);
    await this.pausa();
  }

  async digitar(alvo, valor, texto) {
    await this.rolar(alvo);
    await this.#anel(alvo, true);
    await alvo.click();
    await alvo.fill("");
    await alvo.pressSequentially(valor, { delay: 35 });
    await this.#anel(alvo, false);
    if (texto) this.acao(texto);
    await this.pausa(0.6);
  }

  #atual() {
    if (!this.cenas.length) throw new Error("demo: abra uma cena antes das ações");
    return this.cenas[this.cenas.length - 1];
  }

  async #rotulo() {
    await this.page.evaluate(pintarRotulo, this.texto);
  }

  async #anel(alvo, ligar) {
    if (!ligar) {
      await this.page.evaluate(() => document.querySelectorAll(".demo-anel").forEach((e) => e.remove()));
      return;
    }
    const box = await alvo.boundingBox();
    if (box) await this.page.evaluate(pintarAnel, box);
  }

  /** Fecha a página (o vídeo só é gravado no fechamento) e grava os artefatos. */
  async finalizar() {
    const nome = path.basename(this.testInfo.file).replace(/\.spec\.js$/, "");
    const dir = path.join(SAIDA, nome);
    fs.mkdirSync(dir, { recursive: true });
    const duracao = this.agora();
    const video = this.page.video();
    await this.page.close();
    if (video) await video.saveAs(path.join(dir, "video.webm"));

    const vp = this.page.viewportSize();
    const cenas = this.cenas.map((c, i) => ({
      ordem: i + 1,
      titulo: c.titulo,
      inicio: relogio(c.inicio_ms),
      inicio_ms: c.inicio_ms,
      fim_ms: i + 1 < this.cenas.length ? this.cenas[i + 1].inicio_ms : duracao,
      acoes: c.acoes.map((a) => ({ t: relogio(a.t_ms), t_ms: a.t_ms, texto: a.texto })),
      notas: c.notas,
    }));
    const meta = {
      nome,
      ...this.info,
      situacao: this.testInfo.status,
      duracao_s: Math.round(duracao / 100) / 10,
      executado_em: new Date().toISOString(),
      versao: process.env.DEMO_GIT_SHA || "desconhecida",
      resolucao: `${vp.width}x${vp.height}`,
      fps: 25,
      formato: "webm (VP9); o run.sh gera também o MP4 (H.264)",
      pausa_ms: PAUSA,
      dados: "fictícios (seed do e2e/demo/run.sh: escola, município e gestora inventados)",
      rede_externa_bloqueada: [...this.externos].sort(),
      cenas,
      passos: cenas.flatMap((c) => c.acoes.map((a) => ({ cena: c.ordem, t: a.t, acao: a.texto }))),
    };
    fs.writeFileSync(path.join(dir, "metadata.json"), JSON.stringify(meta, null, 2) + "\n");
    fs.writeFileSync(path.join(dir, "script.md"), roteiro(meta));
  }
}

/** O roteiro para a edição, a partir do metadata. */
export function roteiro(m) {
  const L = [];
  L.push(`# ${m.titulo}`, "");
  L.push(`**Descrição sugerida:** ${m.descricao}`, "");
  L.push(`**Para quem:** ${(m.publicos || []).join(", ")} · **Funcionalidade:** ${m.funcionalidade}`, "");
  L.push(`Vídeo bruto: \`video.webm\`, ${m.resolucao}, ${m.duracao_s} s, versão \`${m.versao}\`. Dados fictícios.`, "");
  L.push("## Capítulos (para colar na descrição do YouTube)", "");
  for (const c of m.cenas) L.push(`${c.inicio} ${c.titulo}`);
  L.push("");
  L.push("## Cenas", "");
  for (const c of m.cenas) {
    L.push(`### ${c.ordem}. ${c.titulo} (${c.inicio} a ${relogio(c.fim_ms)})`, "");
    for (const a of c.acoes) L.push(`- ${a.t} ${a.texto}`);
    if (c.notas.length) {
      L.push("", "Edição:");
      for (const n of c.notas) L.push(`- ${n}`);
    }
    L.push("");
  }
  L.push("## Observações gerais de edição", "");
  L.push("- As pausas entre os passos existem para o corte: dá para acelerar sem perder o clique.");
  L.push("- O anel laranja marca o alvo de cada clique; o rótulo no canto inferior esquerdo, a cena.");
  L.push("- Dizer, na abertura ou na descrição, que é uma demonstração com dados fictícios.");
  L.push("");
  return L.join("\n");
}

export const test = base.extend({
  demo: async ({ page, context }, use, testInfo) => {
    const seed = lerSeed();
    const d = new Demo(page, testInfo, seed);
    await context.route("**/*", (route) => {
      const u = new URL(route.request().url());
      if (u.protocol === "data:" || u.protocol === "blob:" || LOCAIS.has(u.hostname)) return route.continue();
      d.externos.add(u.host);
      return route.abort();
    });
    await context.addInitScript(
      ([token, papel]) => {
        try {
          localStorage.setItem("edumaps.tour.automatico", "off");
          if (token && !localStorage.getItem("edumaps_gestor_token")) {
            localStorage.setItem("edumaps_gestor_token", token);
            localStorage.setItem("edumaps_sessao_papel", papel || "gestor");
          }
        } catch {
          /* página sem storage (ex.: about:blank) */
        }
      },
      [seed.token, seed.papel],
    );
    d.t0 = Date.now();
    await use(d);
    await d.finalizar();
  },
});

export { expect };
