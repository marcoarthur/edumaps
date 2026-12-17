// e2e/demo/playwright.config.js
//
// Os testes de demonstração (#974): cada um valida um fluxo e grava o vídeo
// bruto, com o metadata.json e o roteiro (script.md), em e2e-demo-output/.
// Rodar pelo e2e/demo/run.sh (sobe o backend contra o banco de fixtures, faz
// o seed e roda este config no contêiner do Playwright). Não entra no vitest.
import { defineConfig } from "@playwright/test";

const [W, H] = (process.env.DEMO_RES || "1280x720").split("x").map(Number);
const PORTA = Number(process.env.DEMO_PORT || 4974);
const DIST = "e2e-demo-output/.dist";

export default defineConfig({
  testDir: ".",
  testMatch: /.*\.spec\.js$/,
  outputDir: "../../e2e-demo-output/.playwright",
  // Um demo por vez: o vídeo e o relógio do roteiro não podem disputar CPU.
  workers: 1,
  fullyParallel: false,
  retries: 0,
  // O demo é lento de propósito (pausas para a edição); 3 min por demo.
  timeout: 180_000,
  globalTimeout: 600_000,
  reporter: [["list"]],
  use: {
    baseURL: `http://127.0.0.1:${PORTA}`,
    viewport: { width: W, height: H },
    deviceScaleFactor: 1,
    locale: "pt-BR",
    // O locale do Playwright não chega ao campo de data do Chromium: sem o
    // --lang, ele mostra mm/dd/aaaa.
    launchOptions: { args: ["--lang=pt-BR"] },
    timezoneId: "America/Sao_Paulo",
    colorScheme: "light",
    // O service worker do PWA mostraria "Nova versão disponível" no vídeo.
    serviceWorkers: "block",
    // O rótulo e o anel do demo são injetados; a página do Mural tem CSP.
    bypassCSP: true,
    video: { mode: "on", size: { width: W, height: H } },
    actionTimeout: 15_000,
    trace: "off",
  },
  webServer: {
    // A SPA é construída uma vez por execução do run.sh (DEMO_BUILD=1 no
    // primeiro demo), fora do dist/ do repositório; o preview faz o proxy de
    // /api e /mural para o backend do demo (EDUMAPS_BACKEND_URL).
    command:
      (process.env.DEMO_BUILD === "0" ? "" : `npx vite build --outDir ${DIST} --emptyOutDir --logLevel error && `) +
      `npx vite preview --outDir ${DIST} --host 127.0.0.1 --port ${PORTA} --strictPort`,
    cwd: "../..",
    url: `http://127.0.0.1:${PORTA}`,
    timeout: 240_000,
    reuseExistingServer: false,
  },
});
