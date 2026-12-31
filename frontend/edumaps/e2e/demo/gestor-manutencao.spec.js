// e2e/demo/gestor-manutencao.spec.js
//
// Demo (#1153, rodada DN): a diretora vê o que consertar na escola, a partir
// do Censo, informa o custo e a fonte de uma necessidade e a transforma em ação
// do plano de gestão. O EduMaps não estima preço. Dados fictícios do seed
// (backend/script/e2e_demo.pl, demo gestor-manutencao).
import { test, expect } from "./lib/demo.js";

test("gestor-manutencao @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "O plano de manutenção: do Censo à ação do plano",
    descricao:
      "A diretora vê o que falta na escola pelo Censo (o banheiro acessível, as rampas, a quadra), informa o custo e a fonte de uma necessidade e a transforma em ação do plano de gestão com um clique. O EduMaps não estima preço: o custo é o que ela informar.",
    funcionalidade: "Plano de manutenção da escola",
    publicos: ["gestor"],
  });

  // Cena 1 — O que falta, pelo Censo.
  await demo.cena("O que consertar na escola?", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/manutencao", "A diretora abre o plano de manutenção.");
  await expect(page.getByRole("heading", { name: "Plano de manutenção" })).toBeVisible();
  const totais = page.getByRole("region", { name: "Totais" });
  await demo.destacar(totais, "No alto, as necessidades abertas, essenciais e desejáveis, e quanto custam pelo que ela informou.", 3.5);
  const banheiro = page.getByRole("listitem").filter({ hasText: "Banheiro acessível" }).first();
  await expect(banheiro).toBeVisible();
  await expect(page.getByRole("listitem").filter({ hasText: "Rampas" }).first()).toBeVisible();
  await demo.destacar(banheiro, "O Censo diz que falta o banheiro acessível, que é essencial; as rampas e a quadra também aparecem.", 4);

  // Cena 2 — O custo e a fonte.
  await demo.cena("O custo e a fonte", "O EduMaps não estima preço");
  await demo.clicar(banheiro.getByRole("button", { name: "Custo e fonte" }), "Ela informa o custo e a fonte do banheiro acessível.");
  await banheiro.getByLabel("Custo estimado (R$)").fill("18000");
  await banheiro.getByLabel("Fonte").selectOption("fundeb");
  demo.acao("Dezoito mil reais, pelo Fundeb, como a prefeitura indicou.");
  await demo.clicar(banheiro.getByRole("button", { name: "Salvar" }), "E salva.");
  await expect(banheiro).toContainText("Fundeb");

  // Cena 3 — Vira ação do plano.
  await demo.cena("Vira ação do plano", "Com o custo e a fonte");
  await demo.clicar(banheiro.getByRole("button", { name: "Virar ação do plano" }), "Agora ela transforma a necessidade em ação do plano de gestão.");
  await demo.destacar(banheiro.locator("form"), "A ação entra no objetivo de manutenção e infraestrutura do plano vigente, com o custo e a fonte.", 3.5);
  await demo.clicar(banheiro.getByRole("button", { name: "Criar a ação" }), "Ela cria a ação.");
  await expect(page.getByRole("link", { name: "Ver no plano" }).first()).toBeVisible();
  demo.nota("A necessidade fica ligada à ação: daqui ela abre o plano; o calendário passa a mostrar o prazo, se houver.");
  await demo.pausa(1);
});
