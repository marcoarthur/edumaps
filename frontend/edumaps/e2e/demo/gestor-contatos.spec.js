// e2e/demo/gestor-contatos.spec.js
//
// Demo (#1158, rodada DP): a diretora monta a agenda da escola: importa da
// folha os profissionais (nome e cargo, em grupos), cola a lista do conselho
// escolar e busca um nome. Dados fictícios do seed (backend/script/e2e_demo.pl,
// demo gestor-contatos); os e-mails são de domínio de exemplo.
import { test, expect } from "./lib/demo.js";

test("gestor-contatos @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "Contatos e grupos: a agenda da escola, da folha e da lista colada",
    descricao:
      "A diretora traz da folha os profissionais da escola (nome e cargo, já nos grupos), cola a lista do conselho escolar com e-mail e telefone e busca um nome. A folha não traz contato; a agenda serve às reuniões e aos avisos da escola.",
    funcionalidade: "Contatos e grupos",
    publicos: ["gestor"],
  });

  // Cena 1 — Da folha.
  await demo.cena("A agenda da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/contatos", "A diretora abre a agenda de contatos.");
  await expect(page.getByRole("heading", { name: "Agenda de contatos" })).toBeVisible();
  const folha = page.locator('[data-tour="contatos-folha"]');
  await demo.destacar(folha, "Ela pode trazer da folha de pagamento os profissionais da escola, com o nome e o cargo.", 3.5);
  await demo.clicar(folha.getByRole("button", { name: "Importar da folha" }), "E importa da folha.");
  const grupos = page.locator('[data-tour="contatos-grupos"]');
  await expect(grupos).toContainText("Professores");
  await demo.destacar(grupos, "Os profissionais entram nos grupos da folha, como Professores. A folha não traz e-mail nem telefone.", 4);

  // Cena 2 — A lista colada.
  await demo.cena("A lista do conselho escolar", "Uma linha por pessoa");
  const importar = page.locator('[data-tour="contatos-importar"]');
  await importar.locator("textarea").fill(
    "Rita Exemplo; rita@exemplo.org; +55 11 90000-0001; Conselho escolar\n" +
    "Paulo Modelo; paulo@exemplo.org; +55 11 90000-0002; Conselho escolar");
  demo.acao("Ela cola a lista do conselho escolar: nome, e-mail, telefone e grupo.");
  await demo.destacar(importar, "Uma linha por pessoa, separada por ponto e vírgula; o grupo é opcional.", 3);
  await demo.clicar(importar.getByRole("button", { name: "Importar", exact: true }), "E importa.");
  await expect(grupos).toContainText("Conselho escolar");

  // Cena 3 — A busca.
  await demo.cena("Achar um contato", "Pela busca");
  const lista = page.locator('[data-tour="contatos-lista"]');
  await lista.getByPlaceholder("Buscar…").fill("Rita");
  demo.acao("Ela busca a Rita.");
  await expect(lista).toContainText("rita@exemplo.org");
  await demo.destacar(lista, "A agenda acha a Rita, com o e-mail e o telefone. Daqui saem os convites das reuniões.", 3.5);
  await demo.pausa(1);
});
