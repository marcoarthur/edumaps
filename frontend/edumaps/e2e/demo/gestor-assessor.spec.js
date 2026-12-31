// e2e/demo/gestor-assessor.spec.js
//
// Demo (#1169, rodada DS): a diretora abre o painel e lê "O que merece
// atenção". O assessor cruza o plano de manutenção (as necessidades
// essenciais que vieram do Censo, sem fonte de recurso) com o PDDE recebido
// no ano, com a fonte e o ano. Ela lê o que a norma permite e transforma o
// aponte numa ação do plano de gestão. Aponta, não prescreve. Dados fictícios
// do seed (backend/script/e2e_demo.pl, demo gestor-assessor).
import { test, expect } from "./lib/demo.js";

test("gestor-assessor @demo", async ({ demo, page }) => {
  const { escola, inep } = demo.seed;
  demo.meta({
    titulo: "O assessor do gestor: o que merece atenção na escola",
    descricao:
      "A diretora abre o painel e lê o que merece atenção: o assessor cruza as necessidades do plano de manutenção com o PDDE recebido, com a fonte e o ano. Ela vê o que a norma permite e transforma o aponte numa ação do plano. O assessor aponta; não prescreve.",
    funcionalidade: "Assessor do gestor",
    publicos: ["gestor"],
  });

  await demo.cena("O que merece atenção", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  const card = page.locator('[data-tour="gestor-atencao"]');
  await card.scrollIntoViewIfNeeded();
  await expect(card.getByRole("heading", { name: "O que merece atenção" })).toBeVisible();
  const aponte = card.getByTestId("aponte").first();
  await expect(aponte).toContainText("sem fonte de recurso");
  await demo.destacar(card, "O assessor lê os dados da escola e aponta o que merece atenção. Quem escolhe é a diretora.", 4);
  await demo.destacar(aponte, "Duas necessidades essenciais do plano de manutenção, o banheiro acessível e as rampas, estão sem fonte de recurso. E a escola recebeu o PDDE no ano, com o valor de custeio e de capital.", 6);

  await demo.cena("A norma e a decisão", "O aponte vira ação do plano");
  const norma = aponte.getByText("O que a norma permite");
  await norma.click();
  await demo.pausa(1);
  await demo.destacar(aponte, "Antes de decidir, ela abre o que a norma permite. Quando não há trecho da norma para sugerir, a tela diz para conferir com a secretaria: não é parecer.", 5.5);
  await aponte.getByRole("button", { name: "Virar ação" }).click();
  const fonte = aponte.getByLabel("Fonte");
  await fonte.selectOption("pdde");
  await aponte.getByLabel("Natureza").selectOption("capital");
  await demo.destacar(aponte.locator("form"), "O aponte vira uma ação do plano de gestão, já com a descrição. Ela escolhe o PDDE de capital como fonte.", 4.5);
  await aponte.getByRole("button", { name: "Criar a ação" }).click();
  await expect(page.getByText("Ação criada no plano.")).toBeVisible();
  await demo.pausa(1.5);

  await demo.ir("/gestor/planos", "Ela abre o plano de gestão.");
  await page.getByRole("link", { name: "Plano de gestão 2025" }).click();
  const obj = page.getByText("O que o assessor apontou").first();
  await expect(obj).toBeVisible();
  await obj.scrollIntoViewIfNeeded();
  await demo.destacar(obj, "A ação entrou no objetivo do que o assessor apontou, e o aponte sai da lista de atenção.", 4.5);
  await demo.pausa(1);
});
