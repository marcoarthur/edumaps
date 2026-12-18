// e2e/demo/relacoes-associacoes.spec.js
//
// Demo (#989): a diretora procura as associações perto da escola (CNPJ aberto
// da Receita Federal), registra uma nas Relações institucionais (a entidade e
// a relação de parceria) e, com a parceria acertada, publica no Mural.
// Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("relacoes-associacoes @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "Relações institucionais: achar uma associação perto e registrar a parceria",
    descricao:
      "A diretora procura as associações de cultura, esporte e educação perto da escola, pela distância e sem nota, a partir do cadastro público de CNPJ. Registra uma nas relações da escola com um clique, completa o que a associação informar e, com a parceria acertada, publica no Mural Público.",
    funcionalidade: "Relações institucionais: as associações do entorno",
    publicos: ["gestor", "terceiro setor"],
  });

  // Cena 1 — Procurar perto da escola.
  await demo.cena("Procurar perto da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/relacoes", "A diretora abre as relações institucionais da escola.");
  await demo.clicar(page.getByRole("button", { name: "Entidades externas" }), "Vai às entidades externas.");
  await demo.clicar(page.getByRole("button", { name: "Procurar perto da escola" }), "E clica em Procurar perto da escola.");
  const busca = page.getByTestId("procurar-associacoes");
  await demo.clicar(busca.getByRole("button", { name: "Procurar", exact: true }), "Procura sem filtro.");
  await expect(busca.getByTestId("procurar-item")).toHaveCount(4);
  await demo.destacar(busca.getByTestId("procurar-perto"),
    "As associações de cultura, esporte e educação a até 3 km, da mais perto para a mais longe, sem nota nem indicação.", 3.5);
  await demo.digitar(busca.getByTestId("procurar-nome"), "capoeira", "Ela procura uma oficina de capoeira pelo nome.");
  await demo.clicar(busca.getByRole("button", { name: "Procurar", exact: true }), "Procura.");
  const item = busca.getByTestId("procurar-item");
  await expect(item).toHaveCount(1);
  await demo.destacar(item, "Capoeira Raízes do Quilombo, a uns 450 metros da escola, no Jardim Primavera.", 2.5);
  demo.nota("Destacar a frase final: a área vem da atividade declarada à Receita; a escola confere se a associação existe e atende.");

  // Cena 2 — Registrar nas relações.
  await demo.cena("Registrar nas relações", "Do achei para o estou tratando");
  await demo.clicar(item.getByRole("button", { name: "Registrar nas relações" }), "Com um clique, ela registra a associação nas relações.");
  const abrir = item.getByRole("link", { name: "Nas relações: abrir a relação" });
  await expect(abrir).toBeVisible();
  await demo.destacar(page.getByText("Capoeira Raízes do Quilombo", { exact: true }).first(),
    "A associação vira uma entidade da escola, com o CNPJ. O telefone e o endereço, a associação informa.", 3);
  await demo.clicar(abrir, "Ela abre a relação de parceria que nasceu junto.");
  await expect(page.getByText("Parceria com Capoeira Raízes do Quilombo").first()).toBeVisible();
  await demo.destacar(page.getByText("Parceria com Capoeira Raízes do Quilombo").first(),
    "A relação de parceria, aberta, com a próxima ação: confirmar se a associação atende e pedir orçamento.", 3);
  const rel = page.url().match(/\/gestor\/relacoes\/(\d+)/)[1];

  // Cena 3 — Publicar a parceria no Mural.
  await demo.cena("A parceria no Mural", "Com o CNPJ, sem redigitar");
  const bloco = page.getByTestId(`mural-parceria-${rel}`);
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), "Com a parceria acertada, ela clica em Publicar no Mural.");
  await demo.digitar(bloco.getByLabel(/Base legal/), "Acordo de cooperação (Lei 13.019/2014)", "Informa a base legal: um acordo de cooperação, sem dinheiro.");
  await demo.clicar(bloco.getByRole("button", { name: /Salvar e ver a prévia/ }), "Salva e confere a prévia.");
  const previa = bloco.getByTestId("mural-previa");
  await expect(previa).toContainText("Capoeira Raízes do Quilombo");
  await demo.destacar(previa, "A prévia traz a associação, o CNPJ que veio da busca e a situação na Receita.", 3);
  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), "Publica.");
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");
  await demo.ir(`/mural/${inep}`, "Na página pública, a família vê a parceria.");
  const entrada = page.locator("article").filter({ hasText: "Capoeira Raízes do Quilombo" });
  await expect(entrada).toBeVisible();
  await demo.destacar(entrada, "A parceria da escola com a associação do bairro, com o CNPJ e o selo de dado autodeclarado.", 3);
  await demo.pausa(1);
});
