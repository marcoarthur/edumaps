// e2e/auditoria/playwright.config.js — a auditoria de telas (#1015).
//
// Mede o build local (vite preview) com o /api apontado para AUD_BACKEND
// (padrão: o LXC, que tem os dados no volume do produto; a base local não
// representa o produto em volume, ver AGENTS.md). Rodar pelo run.sh.
import { defineConfig } from "@playwright/test";

const PORTA = Number(process.env.AUD_PORTA ?? 4979);
const DIST = "e2e-demo-output/.dist-auditoria";

export default defineConfig({
  testDir: ".",
  testMatch: /medir\.spec\.js$/,
  // uma página por vez: com duas, o LXC devolve 504 nas rotas pesadas
  workers: Number(process.env.AUD_WORKERS ?? 1),
  retries: 0,
  reporter: [["line"]],
  outputDir: "../../e2e-demo-output/.pw-auditoria",
  use: {
    baseURL: `http://127.0.0.1:${PORTA}`,
    locale: "pt-BR",
    timezoneId: "America/Sao_Paulo",
    serviceWorkers: "block",
    deviceScaleFactor: 1,
    launchOptions: { args: ["--lang=pt-BR"] },
  },
  webServer: {
    command: `npx vite build --outDir ${DIST} --emptyOutDir --logLevel error && npx vite preview --outDir ${DIST} --host 127.0.0.1 --port ${PORTA} --strictPort`,
    cwd: "../..",
    url: `http://127.0.0.1:${PORTA}`,
    timeout: 300_000,
    reuseExistingServer: false,
    env: { EDUMAPS_BACKEND_URL: process.env.AUD_BACKEND ?? "http://ubatexu.lan:8080" },
  },
});
