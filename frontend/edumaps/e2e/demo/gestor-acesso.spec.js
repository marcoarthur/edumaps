// e2e/demo/gestor-acesso.spec.js
//
// Demo (#1177, rodada CG): a diretora chega ao EduMaps, procura a escola pelo
// nome (sem saber o INEP), confere qual é e cria a conta; entra no painel.
// Dados fictícios do seed (backend/script/e2e_demo.pl, demo gestor-acesso).
import { test, expect } from "./lib/demo.js";

test("gestor-acesso @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Área do gestor: como a diretora cria a conta da escola",
    descricao:
      "A diretora procura a escola pelo nome, sem precisar saber o código INEP, confere o município, a UF e a rede antes de cadastrar, e lê que a secretaria confirma a conta quando a rede usa o EduMaps. Depois do cadastro, entra direto no painel da escola.",
    funcionalidade: "Acesso do gestor",
    publicos: ["gestor", "secretaria"],
  });
  // a sessão da diretora do seed não entra neste vídeo: quem chega ainda não tem conta
  await page.addInitScript(() => window.localStorage.removeItem("edumaps_gestor_token"));

  // Cena 1 — A área do gestor.
  await demo.cena("Criar a conta da escola", "Escola Municipal Sucupira (dados fictícios)");
  await demo.ir("/gestor?modo=cadastro", "A diretora abre a área do gestor, em \"Criar conta\".");
  await demo.destacar(page.getByTestId("cadastro-confirmacao"), "A tela diz de saída: se a secretaria da rede usa o EduMaps, ela confirma a conta; o resto funciona desde já.", 4);

  // Cena 2 — A escola pelo nome.
  await demo.cena("A escola pelo nome", "Sem precisar do código INEP");
  await page.getByRole("combobox").fill("Sucupira");
  demo.acao("Ela digita o nome da escola.");
  const opcao = page.getByRole("option", { name: /Escola Municipal Sucupira/ });
  await expect(opcao).toBeVisible();
  await demo.destacar(opcao, "A sugestão traz o município, a UF e a rede: dá para separar escolas de mesmo nome.", 3);
  await demo.clicar(opcao, "Escolhe a escola.");
  const cartao = page.getByTestId("cadastro-escola");
  await expect(cartao).toContainText("INEP 60974008");
  await demo.destacar(cartao, "Antes de cadastrar, ela vê qual é a escola, com o INEP. Errou? \"Trocar\".", 3.5);

  // Cena 3 — Os dados.
  await demo.cena("Os dados da diretora", "Nome, e-mail e senha");
  await page.getByPlaceholder("Seu nome completo").fill("Diretora Joana (fictícia)");
  await page.getByPlaceholder("voce@escola.gov.br").fill("diretora.sucupira@exemplo.test");
  await page.getByPlaceholder("Mínimo 6 caracteres").fill("senha-de-demonstracao");
  demo.acao("Preenche o nome, o e-mail e a senha.");
  await demo.clicar(page.getByRole("button", { name: /cadastrar e entrar/i }), "Cadastra.");

  // Cena 4 — O painel.
  await demo.cena("O painel da escola", "Direto, sem entrar de novo");
  await page.waitForURL(/\/gestor\/painel/);
  await expect(page.getByRole("heading", { level: 1 })).toBeVisible();
  await demo.destacar(page.getByRole("heading", { level: 1 }), "O cadastro já entra no painel da escola.", 3);
  await demo.pausa(1);
});
