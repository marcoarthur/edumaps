// e2e/demo/escola-busca.spec.js
//
// Demo (#1135, rodada DM, DM-02): a busca de escolas, a porta de entrada aberta. Escola real do banco de fixtures
// (dados públicos do Censo), sem login.
import { test, expect } from "./lib/demo.js";

test("escola-busca @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Achar uma escola pelo nome",
    descricao:
      "Qualquer pessoa, sem login, procura uma escola pública pelo nome ou pelo município, vê a escola na lista com o município e abre o painel público dela.",
    funcionalidade: "Busca de escolas",
    publicos: ["comunidade", "gestor", "pesquisa", "imprensa"],
  });

  await demo.cena("Achar a escola", "Dados públicos do Censo Escolar, sem login");
  await demo.ir("/escola/search", "Na busca de escolas, qualquer pessoa procura pelo nome ou pelo município.");
  await demo.digitar(page.getByPlaceholder("Ex: Paulo Freire"), "Signorini", "Ela escreve parte do nome da escola.");
  await demo.clicar(page.getByRole("button", { name: "Buscar Escolas" }), "E busca.");
  await page.keyboard.press("Escape");

  const painel = page.locator('a[href="/escola/panel?inep=35457197"]').first();
  await expect(painel).toBeVisible({ timeout: 20_000 });
  await demo.clicar(painel, "Ela abre o painel da escola.");
  await expect(page).toHaveURL(/inep=35457197/, { timeout: 20_000 });
  await demo.destacar(page.getByRole("heading", { level: 1 }), "E chega ao painel público da escola.", 3);
  await demo.pausa(1);
});
