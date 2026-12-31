// e2e/demo/gestor-inventario.spec.js
//
// Demo (#1155, rodada DO): a diretora começa o inventário pelo Censo, marca
// um bem com a conservação ruim e o vê no plano de manutenção. Dados fictícios
// do seed (backend/script/e2e_demo.pl, demo gestor-inventario).
import { test, expect } from "./lib/demo.js";

test("gestor-inventario @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "O inventário da escola: do Censo ao plano de manutenção",
    descricao:
      "A diretora começa o inventário pelo que o Censo registrou da escola, importa os recursos, marca o pátio coberto com a conservação ruim e o encontra no plano de manutenção, com a categoria da lista do Censo, pronto para ganhar custo e fonte.",
    funcionalidade: "Inventário escolar",
    publicos: ["gestor"],
  });

  // Cena 1 — O Censo.
  await demo.cena("O inventário começa pelo Censo", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/inventario", "A diretora abre o inventário da escola.");
  await expect(page.getByRole("heading", { name: "Inventário da escola" })).toBeVisible();
  const censo = page.locator('[data-tour="inventario-censo"]');
  await expect(censo).toContainText("Dados do Censo Escolar");
  await demo.destacar(censo, "A primeira aba mostra o que o Censo Escolar registrou da escola, só para leitura.", 3.5);
  await demo.clicar(page.locator('[data-tour="inventario-importar"]'), "Ela importa o Censo para começar o inventário.");

  // Cena 2 — Um bem em mau estado.
  await demo.cena("Os recursos", "A conservação de cada bem");
  const abas = page.locator('[data-tour="inventario-abas"]');
  await demo.clicar(abas.getByRole("button", { name: "Recursos" }), "Na aba dos recursos, estão os bens importados.");
  const linha = page.locator("div.p-3").filter({ hasText: "Pátio coberto" }).filter({ has: page.getByRole("button", { name: "Editar" }) }).first();
  await expect(linha).toBeVisible();
  await demo.clicar(linha.getByRole("button", { name: "Editar" }), "O telhado do pátio coberto está com goteiras: ela abre o item.");
  await page.getByLabel("Conservação").selectOption("ruim");
  demo.acao("Marca a conservação como ruim.");
  await demo.clicar(page.getByRole("button", { name: "Salvar", exact: true }), "E salva.");
  const marcado = page.locator("div.p-3").filter({ hasText: "conservação ruim (no plano de manutenção)" }).first();
  await expect(marcado).toBeVisible();
  await demo.destacar(marcado, "A linha avisa: com a conservação ruim, o bem vai ao plano de manutenção.", 3.5);

  // Cena 3 — No plano de manutenção.
  await demo.cena("No plano de manutenção", "Pronto para ganhar custo e fonte");
  await demo.ir("/gestor/manutencao", "Ela abre o plano de manutenção.");
  const doInventario = page.getByRole("listitem").filter({ hasText: "Pátio coberto" }).first();
  await expect(doInventario).toContainText("pelo inventário");
  await expect(doInventario).toContainText("Desejável");
  await demo.destacar(doInventario, "O pátio está lá, com a origem no inventário. É desejável, como na lista do Censo, e não conta entre as essenciais.", 4.5);
  await demo.pausa(1);
});
