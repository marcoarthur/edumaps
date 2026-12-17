// e2e/demo/mural-publicar-pdde.spec.js
//
// Demo (#975): o demonstrativo do PDDE no Mural: o recebido, dado oficial do
// FNDE, ao lado do gasto declarado no plano e do saldo estimado. Nunca a lista
// do que foi comprado. Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("mural-publicar-pdde @demo", async ({ demo, page }) => {
  const { inep } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como publicar o demonstrativo do PDDE da escola",
    descricao:
      "A diretora publica no Mural Público o demonstrativo do PDDE: o recebido, dado oficial do FNDE, o total gasto declarado no plano de gestão e o saldo estimado. A lista do que foi comprado, o fornecedor e a nota fiscal nunca vão.",
    funcionalidade: "Mural Público da Escola: demonstrativo do PDDE",
    publicos: ["gestor", "secretaria", "conselho escolar", "controle"],
  });

  // Cena 1 — O dinheiro da escola.
  await demo.cena("O dinheiro da escola", "Escola Municipal Ipê Amarelo (dados fictícios)");
  await demo.ir("/gestor/dinheiro", "A diretora abre o dinheiro da escola: os repasses do PDDE de 2025.");
  const bloco = page.getByTestId("mural-pdde-2025");
  await demo.destacar(page.getByTestId("pdde-mural"), "O demonstrativo de 2025 pode ir ao Mural Público.", 2);
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Clica em "Publicar no Mural".');

  // Cena 2 — A prévia: o oficial e o declarado.
  await demo.cena("O recebido e o gasto", "O dado oficial do FNDE ao lado do declarado pela escola");
  const pdde = bloco.getByTestId("mural-previa-pdde");
  await expect(pdde).toContainText("Recebido do FNDE");
  await expect(pdde).toContainText("Gasto declarado");
  await expect(bloco.getByTestId("mural-previa")).not.toContainText("Livraria");
  await demo.destacar(pdde, "A prévia mostra o recebido do FNDE por parcela, com o selo de dado oficial, o gasto declarado no plano e o saldo estimado.", 4);
  demo.nota("Pausa longa: destacar o selo de dado oficial do FNDE e o de autodeclarado no gasto. A lista de compras e o fornecedor não aparecem.");
  await demo.digitar(bloco.getByPlaceholder("Ex.: o saldo vai para a reforma do pátio."), "A 2ª parcela chegou em setembro; o saldo vai para a reforma do pátio.", "Ela escreve uma nota para as famílias.");
  await demo.clicar(bloco.getByRole("button", { name: /Salvar e ver a prévia/ }), "Salva e confere a prévia.");
  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), 'Clica em "Publicar no Mural".');
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma a publicação.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");

  // Cena 3 — No Mural.
  await demo.cena("O demonstrativo na página pública", "O que a escola já afixa no mural físico");
  await demo.ir(`/mural/${inep}`, "Abre a página pública do Mural da escola.");
  const bloc = page.locator("article .pdde");
  await expect(bloc).toBeVisible();
  await demo.destacar(bloc, "O demonstrativo aparece com a tabela das parcelas, a fonte do FNDE, o gasto declarado e a nota da escola.", 4);
  demo.nota("Destacar a fonte (FNDE) com a data de atualização.");
  await demo.pausa(1);
});
