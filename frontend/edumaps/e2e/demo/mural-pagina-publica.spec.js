// e2e/demo/mural-pagina-publica.spec.js
//
// Demo (#975): a página pública do Mural, como a família e o conselho a veem,
// sem login: o "N de M", o filtro por tipo, o selo e o demonstrativo do PDDE.
// O seed publica uma ação, uma meta, uma parceria, uma pesquisa e o PDDE.
import { test, expect } from "./lib/demo.js";

test("mural-pagina-publica @demo", async ({ demo, page }) => {
  const { inep } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como ler a página pública de uma escola",
    descricao:
      "A página do Mural Público da escola, aberta a qualquer pessoa: quantas publicações de cada tipo a escola fez, o filtro por tipo, o selo de dado autodeclarado e o demonstrativo do PDDE com o dado oficial do FNDE.",
    funcionalidade: "Mural Público da Escola: a página pública",
    publicos: ["família", "conselho escolar", "controle", "secretaria"],
  });

  // Cena 1 — O que a escola publicou.
  await demo.cena("A página pública da escola", "Aberta a qualquer pessoa, sem login");
  await demo.ir(`/mural/${inep}`, "Uma mãe abre a página do Mural da Escola Municipal Ipê Amarelo.");
  const resumo = page.locator("ul").filter({ hasText: "Ação do plano" }).first();
  await expect(resumo).toContainText("1 de 1: Ação do plano");
  await demo.destacar(page.locator(".aviso"), "O aviso diz que o conteúdo é publicado pela gestão da escola, que responde por ele.", 2.5);
  await demo.destacar(resumo, "O \"N de M\" mostra quanto a escola publicou do que poderia publicar, por tipo.", 3);
  demo.nota("Pausa no \"N de M\": é o denominador que impede a vitrine só do que deu certo.");

  // Cena 2 — O filtro por tipo.
  await demo.cena("O filtro por tipo", "Só as parcerias, depois tudo");
  await demo.clicar(page.locator("nav.tipos").getByRole("link", { name: "Parceria" }), 'Filtra por "Parceria".');
  const parceria = page.locator("article").filter({ hasText: "Associação Amigos da Leitura" });
  await expect(parceria).toBeVisible();
  await expect(page.locator("article")).toHaveCount(1);
  await demo.destacar(parceria, "A parceria com a associação, com o CNPJ, a base legal e o botão de contestar.", 2.5);
  await demo.clicar(page.locator("nav.tipos").getByRole("link", { name: "Tudo" }), 'Volta para "Tudo".');

  // Cena 3 — O dinheiro e a pesquisa.
  await demo.cena("O dinheiro do PDDE e a pesquisa", "O oficial ao lado do declarado");
  const pdde = page.locator("article .pdde");
  await expect(pdde).toBeVisible();
  await demo.destacar(pdde, "O demonstrativo do PDDE: o recebido do FNDE, dado oficial com a fonte, e o gasto declarado pela escola.", 4);
  demo.nota("Destacar o selo de dado oficial do FNDE ao lado do selo de autodeclarado.");
  const consulta = page.locator("article").filter({ hasText: "O que a escola deve priorizar em 2026?" });
  await demo.destacar(consulta, "O resultado da pesquisa com as famílias: só o agregado, com o total de respostas.", 3);
  await demo.destacar(page.locator("article .selo").first(), "Cada publicação traz o selo: dado autodeclarado pela gestão da escola.", 2);

  // Cena 4 — Os dados oficiais.
  await demo.cena("Os dados oficiais da escola", "No painel público do EduMaps");
  const rodape = page.locator("p").filter({ hasText: "Os dados oficiais da escola" }).last();
  await demo.destacar(rodape, "No fim da página, o link para os dados oficiais da escola: Censo, Ideb e PDDE.", 2.5);
  await demo.pausa(1);
});
