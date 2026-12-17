// e2e/demo/mural-publicar-consulta.spec.js
//
// Demo (#975): a pesquisa com as famílias só vai ao Mural com 10 respostas.
// Com 9, o EduMaps bloqueia; uma família responde pelo link e a diretora
// publica o resultado agregado (as respostas livres nunca vão).
// Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("mural-publicar-consulta @demo", async ({ demo, page }) => {
  const { inep, pesquisa_id: id, pesquisa_token: token } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como publicar o resultado de uma pesquisa com as famílias",
    descricao:
      "A pesquisa só vai ao Mural Público com pelo menos 10 respostas, e só o resultado agregado: a opção com menos de 3 respostas entra em \"outras\" e as respostas livres nunca vão. Com 9 respostas, o EduMaps bloqueia; com 10, publica.",
    funcionalidade: "Mural Público da Escola: consulta à comunidade",
    publicos: ["gestor", "secretaria", "conselho escolar"],
  });
  const resultados = `/gestor/pesquisas/resultados?pesquisa=${id}`;
  const bloco = page.getByTestId(`mural-consulta-${id}`);

  // Cena 1 — Com 9 respostas, não publica.
  await demo.cena("Com 9 respostas, ainda não", "O mínimo é 10, para proteger quem respondeu");
  await demo.ir(resultados, "A diretora abre o resultado da pesquisa: 9 respostas.");
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Clica em "Publicar no Mural".');
  const bloqueio = bloco.getByTestId("mural-bloqueio");
  await expect(bloqueio).toContainText("10");
  await demo.destacar(bloqueio, "O EduMaps explica: a pesquisa precisa de pelo menos 10 respostas para ir ao Mural.", 3);
  demo.nota("Pausa no aviso: a regra protege quem respondeu, numa escola pequena.");

  // Cena 2 — Uma família responde pelo link.
  await demo.cena("Uma família responde", "Pelo link da pesquisa, sem login");
  await demo.ir(`/p/${token}`, "Uma família abre o link da pesquisa.");
  await demo.clicar(page.getByLabel("Sim", { exact: true }), 'Responde "Sim": o horário de entrada está bom.');
  await demo.clicar(page.getByLabel("A biblioteca"), 'Marca "A biblioteca" como o que melhorar primeiro.');
  await demo.clicar(page.getByRole("button", { name: "Enviar resposta" }), "Envia a resposta.");
  await expect(page.getByTestId("resposta-enviada")).toBeVisible();
  await demo.destacar(page.getByTestId("resposta-enviada"), "A resposta é anônima.", 1.5);

  // Cena 3 — Com 10, publica o agregado.
  await demo.cena("Com 10 respostas, o resultado agregado", "Contagem e percentual por opção");
  await demo.ir(resultados, "A diretora volta ao resultado: agora são 10 respostas.");
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Clica em "Publicar no Mural".');
  const previa = bloco.getByTestId("mural-previa");
  await expect(bloco.getByTestId("mural-previa-pergunta").first()).toBeVisible();
  await expect(previa).not.toContainText("Sugestões");
  await expect(previa).not.toContainText("mãe da Ana");
  await demo.destacar(previa, "A prévia traz só a contagem e o percentual de cada opção; a opção com menos de 3 respostas vai para \"outras\".", 3.5);
  demo.nota("Destacar \"outras opções: menos de 3 respostas\" e que a pergunta de texto livre (Sugestões) não aparece.");
  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), 'Clica em "Publicar no Mural".');
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma a publicação.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");

  // Cena 4 — No Mural.
  await demo.cena("O resultado na página pública", "Com a metodologia e o total de respostas");
  await demo.ir(`/mural/${inep}`, "Abre a página pública do Mural da escola.");
  const entrada = page.locator("article").filter({ hasText: "O que a escola deve priorizar em 2026?" });
  await expect(entrada).toBeVisible();
  await expect(page.locator("body")).not.toContainText("mãe da Ana");
  await demo.destacar(entrada, "O resultado aparece com o total de respostas, a metodologia e o percentual por opção.", 3);
  await demo.pausa(1);
});
