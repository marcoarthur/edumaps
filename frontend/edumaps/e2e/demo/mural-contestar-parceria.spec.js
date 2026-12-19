// e2e/demo/mural-contestar-parceria.spec.js
//
// Demo (#975): alguém da comunidade contesta uma parceria publicada, a
// diretora responde pelo painel e a resposta aparece na página. O texto da
// contestação nunca vai a público. Dados fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("mural-contestar-parceria @demo", async ({ demo, page }) => {
  const { inep } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como contestar uma parceria e como a escola responde",
    descricao:
      "Qualquer pessoa pode contestar uma parceria publicada no Mural Público, sem login. A escola vê o texto, responde em até 15 dias, e a resposta aparece na página. O texto da contestação não é publicado: aparecem só a data e a resposta.",
    funcionalidade: "Mural Público da Escola: a contestação da parceria",
    publicos: ["terceiro setor", "família", "gestor"],
  });
  const parceria = () => page.locator("article").filter({ hasText: "Associação Amigos da Leitura" });

  // Cena 1 — A contestação.
  await demo.cena("Contestar uma parceria", "Sem login, pela página pública");
  await demo.ir(`/mural/${inep}`, "Uma pessoa da associação abre o Mural da escola.");
  await demo.destacar(parceria(), "A parceria publicada diz que está em andamento até dezembro.", 2);
  await demo.clicar(parceria().getByText("Contestar esta informação"), 'Clica em "Contestar esta informação".');
  await demo.digitar(parceria().locator("textarea"), "A contação de histórias terminou em junho; a parceria não está mais em andamento.", "Explica o que está errado, sem dado pessoal.");
  await demo.clicar(parceria().getByRole("button", { name: "Enviar" }), "Envia a contestação.");
  await expect(parceria()).toContainText("A escola tem até");
  await demo.destacar(parceria().locator(".contestacao"), "A página mostra a data da contestação e o prazo de 15 dias para a escola responder.", 3);
  demo.nota("O texto da contestação não aparece na página: só a data e o prazo.");

  // Cena 2 — A escola responde.
  await demo.cena("A escola responde", "Pelo painel da diretora");
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  // #1010: a contestação aparece na frase-resposta, no topo do painel
  const item = page.getByTestId("resposta-item").filter({ hasText: "contestação de parceria" });
  await expect(item).toBeVisible();
  await demo.destacar(item, "No alto do painel, o que a escola precisa resolver: 1 contestação de parceria espera a resposta.", 2.5);
  await demo.clicar(item.getByRole("link", { name: "Responder" }), "Ela clica em Responder e vai ao Mural da escola.");
  const card = page.getByTestId("mural-contestacoes");
  await expect(card).toContainText("1");
  await demo.clicar(card.getByRole("button", { name: "Ver e responder" }), 'Clica em "Ver e responder".');
  await demo.destacar(card.locator("li").first(), "Ela lê o texto da contestação e o prazo para responder.", 2.5);
  await demo.digitar(card.locator("textarea"), "Obrigada pelo aviso. A parceria terminou em junho; vamos atualizar a situação no plano.", "Escreve a resposta, que é pública.");
  await demo.clicar(card.getByRole("button", { name: /Publicar a resposta/ }), "Publica a resposta.");
  await expect(card).toContainText("Sua resposta");

  // Cena 3 — A resposta na página.
  await demo.cena("A resposta na página pública", "A data da contestação e a resposta da escola");
  await demo.ir(`/mural/${inep}`, "Volta à página pública do Mural.");
  await expect(parceria()).toContainText("Resposta da escola");
  await demo.destacar(parceria().locator(".contestacao"), "Abaixo da parceria, a data da contestação e a resposta da escola.", 3.5);
  await demo.pausa(1);
});
