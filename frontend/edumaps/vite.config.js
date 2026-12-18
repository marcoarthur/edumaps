// vite.config.js
import { defineConfig } from "vite";
import { configDefaults } from "vitest/config";
import { svelte } from "@sveltejs/vite-plugin-svelte";
import { svelteTesting } from "@testing-library/svelte/vite";
import tailwindcss from "@tailwindcss/vite";
import { VitePWA } from "vite-plugin-pwa";
import { fileURLToPath, URL } from "node:url";

export default defineConfig(({ mode }) => {
  const isDev = mode === "development";
  // O backend do proxy: o padrão é o morbo local; os demos (#974) sobem o seu.
  const backend = process.env.EDUMAPS_BACKEND_URL || "http://localhost:3000";

  return {
    plugins: [
      tailwindcss(),
      svelte(),
      svelteTesting(),
      VitePWA({
        // Atualização sob demanda (#225): o SW novo espera; o app mostra o
        // aviso "Nova versão disponível" e só ativa quando a pessoa clica.
        // O registro é manual (src/shared/pwa/atualizacao.js, chamado em
        // main.js), por isso `injectRegister: false`.
        registerType: "prompt",
        injectRegister: false,
        // SW próprio em `src/sw.js`; o plugin cuida do manifest e injeta a
        // lista de arquivos do build. Ver src/sw.js para as estratégias.
        strategies: "injectManifest",
        srcDir: "src",
        filename: "sw.js",
        includeAssets: ["favicon.svg"],
        manifest: {
          name: "EduMaps",
          short_name: "EduMaps",
          description:
            "Análise educacional, econômica e demográfica dos municípios brasileiros",
          theme_color: "#1e40af",
          background_color: "#f9fafb",
          display: "standalone",
          start_url: "/",
          icons: [
            { src: "/icons/icon-192.png", sizes: "192x192", type: "image/png" },
            { src: "/icons/icon-512.png", sizes: "512x512", type: "image/png" },
            {
              src: "/icons/icon-512-maskable.png",
              sizes: "512x512",
              type: "image/png",
              purpose: "maskable",
            },
            { src: "/icons/icon-180.png", sizes: "180x180", type: "image/png" },
          ],
        },
        devOptions: { enabled: false },
      }),
    ],

    resolve: {
      alias: {
        // aliases por feature, evita "../../../.." nos imports
        "@/features": fileURLToPath(new URL("./src/features", import.meta.url)),
        "@/shared": fileURLToPath(new URL("./src/shared", import.meta.url)),
        "@/app": fileURLToPath(new URL("./src/app", import.meta.url)),
      },
      conditions: process.env.VITEST ? ["browser"] : undefined,
    },

    test: {
      environment: "jsdom",
      // e2e/ é do Playwright (#974), não do vitest.
      exclude: [...configDefaults.exclude, "e2e/**"],
      setupFiles: ["./src/vitest-setup.js"],
      coverage: {
        provider: "v8",
        include: ["src/features/**/*.{js,svelte}"],
        exclude: ["**/*.test.js"],
      },
    },

    server: {
      port: 5173,
      strictPort: true,
      open: false,
      allowedHosts: ["ubatexu.lan", "molehill-swirl-repair.ngrok-free.dev"],
      proxy: {
        "/api": {
          target: backend,
          changeOrigin: true,
          secure: false,
        },
        // #954: a página pública do Mural é HTML do backend
        "/mural": {
          target: backend,
          changeOrigin: true,
          secure: false,
        },
      },
    },

    build: {
      sourcemap: true,
      outDir: "dist",
      rollupOptions: {
        output: {
          // chunk por feature ajuda o nginx com cache de longo prazo por hash
          manualChunks(id) {
            if (id.includes("leaflet")) return "vendor-leaflet";
            if (id.includes("@carbon")) return "vendor-charts";
            // As dependências num chunk próprio: o bundle principal tinha
            // 2 MiB, no limite do precache do PWA (#1002). O vendor muda
            // pouco e fica no cache entre os deploys. Não há chunk por
            // feature: as features se importam em ciclo (gestor, chat,
            // schools), e chunks em ciclo quebram a ordem de inicialização.
            if (id.includes("node_modules")) return "vendor";
          },
        },
      },
    },
  };
});
