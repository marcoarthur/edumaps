// e2e/demo/mural-publicar-parceria.spec.js
//
// Demo (#975): a diretora publica uma parceria com uma associação de CNPJ
// válido, com a base legal, e confere que o contato do responsável nunca vai.
// Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("mural-publicar-parceria @demo", async ({ demo, page }) => {
  const { inep, relacao_id: rel } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como publicar uma parceria da escola com CNPJ",
    descricao:
      "A diretora publica no Mural Público a parceria com uma associação de CNPJ válido, com a base legal. O nome do responsável, o e-mail, o telefone e o endereço nunca vão. Qualquer pessoa pode contestar a parceria.",
    funcionalidade: "Mural Público da Escola: parcerias",
    publicos: ["gestor", "secretaria", "terceiro setor"],
  });

  // Cena 1 — A relação institucional.
  await demo.cena("A parceria na gestão da escola", "Escola Municipal Ipê Amarelo (dados fictícios)");
  await demo.ir(`/gestor/relacoes/${rel}`, "A diretora abre a relação com a Associação Amigos da Leitura.");
  const bloco = page.getByTestId(`mural-parceria-${rel}`);
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Clica em "Publicar no Mural".');

  // Cena 2 — A prévia: o que vai e o que nunca vai.
  await demo.cena("A prévia da parceria", "O contato do responsável nunca vai a público");
  const previa = bloco.getByTestId("mural-previa");
  await expect(previa).toContainText("Associação Amigos da Leitura");
  for (const nunca of ["Carlos", "amigosdaleitura.test", "99999", "Rua das Flores"]) await expect(previa).not.toContainText(nunca);
  await demo.destacar(previa, "A prévia mostra a entidade, o CNPJ, o assunto, a situação e o período da parceria.", 3);
  demo.nota("Destacar que o nome do responsável, o e-mail, o telefone e o endereço não aparecem na prévia.");
  await demo.digitar(bloco.getByLabel(/Base legal/), "Termo de colaboração (Lei 13.019/2014)", "Ela informa a base legal: o termo de colaboração.");
  await demo.clicar(bloco.getByRole("button", { name: /Salvar e ver a prévia/ }), "Salva e confere a prévia.");
  await expect(previa).toContainText("Lei 13.019/2014");
  await demo.destacar(previa, "A base legal entra na prévia.", 1.5);
  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), 'Clica em "Publicar no Mural".');
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma a publicação.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");

  // Cena 3 — No Mural.
  await demo.cena("A parceria na página pública", "Com o selo e o botão de contestar");
  await demo.ir(`/mural/${inep}`, "Abre a página pública do Mural da escola.");
  const entrada = page.locator("article").filter({ hasText: "Associação Amigos da Leitura" });
  await expect(entrada).toBeVisible();
  await expect(page.locator("body")).not.toContainText("Carlos");
  await demo.destacar(entrada, "A parceria aparece com a entidade, o CNPJ, a base legal e o selo de dado autodeclarado.", 3);
  await demo.destacar(entrada.getByText("Contestar esta informação"), "Qualquer pessoa pode contestar a parceria; a escola responde em até 15 dias.", 2);
  demo.nota("Destacar o CNPJ e a base legal; o botão de contestar fecha o vídeo.");
  await demo.pausa(1);
});
