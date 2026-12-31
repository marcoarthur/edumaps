// e2e/demo/escola-painel.spec.js
//
// Demo (#1135, rodada DM, DM-02): o painel público da escola. Escola real do
// banco de fixtures (dados públicos do Censo e do INEP), sem login. O banco do
// vídeo tem só parte das escolas: as posições no município são do recorte, e o
// vídeo diz isso.
import { test, expect } from "./lib/demo.js";

test("escola-painel @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "O painel público da escola",
    descricao:
      "O painel público reúne o que o Censo e o INEP publicam sobre a escola: as matrículas, o IDEB por etapa, os indicadores e os atalhos para o perfil, o dinheiro, o mercado em volta e o Mural. Aberto, sem login.",
    funcionalidade: "Painel da escola",
    publicos: ["comunidade", "gestor", "pesquisa", "imprensa"],
  });

  await demo.cena("O painel da escola", "ANNA DOS R SIGNORINI, Taubaté (SP); dados públicos");
  await demo.ir("/escola/panel?inep=35457197", "O painel público da escola abre sem login.");
  const titulo = page.getByRole("heading", { level: 1 });
  await expect(titulo).toBeVisible({ timeout: 20_000 });
  await demo.destacar(titulo, "O nome, a rede, o município, as matrículas no Censo e o código do INEP.", 3);
  demo.nota("O banco deste vídeo tem só parte das escolas do país: as posições no município são desse recorte, não do Censo inteiro.");
  await demo.pausa(3);
  const indicadores = page.getByRole("heading", { name: "Indicadores" });
  await demo.rolar(indicadores);
  await demo.destacar(indicadores, "Os indicadores da escola, cada um com o ano e a comparação com as outras escolas.", 3);
  await demo.pausa(1);
});
