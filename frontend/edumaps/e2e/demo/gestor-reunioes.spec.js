// e2e/demo/gestor-reunioes.spec.js
//
// Demo (#1153, rodada DN): a diretora abre a reunião do conselho de ontem,
// marca como realizada e registra a ata. A ata fica na conta da escola e nunca
// vai ao Mural. Dados fictícios do seed (backend/script/e2e_demo.pl, demo
// gestor-reunioes); nenhum aviso é enviado.
import { test, expect } from "./lib/demo.js";

test("gestor-reunioes @demo", async ({ demo, page }) => {
  const { escola, reuniao_id } = demo.seed;
  demo.meta({
    titulo: "Reuniões e atas: do conselho de ontem à ata salva",
    descricao:
      "A diretora vê as reuniões da escola, abre a do conselho de ontem, com a pauta, marca como realizada e escreve a ata: o que ficou decidido, quem assume e até quando. A ata fica na conta da escola e nunca vai ao Mural.",
    funcionalidade: "Reuniões e atas",
    publicos: ["gestor"],
  });

  // Cena 1 — A lista.
  await demo.cena("As reuniões da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/reunioes", "A diretora abre as reuniões da escola.");
  await expect(page.getByRole("heading", { name: "Reuniões & Atas" })).toBeVisible();
  const lista = page.locator('[data-tour="reunioes-lista"]');
  await expect(lista).toContainText("Reunião do conselho escolar");
  await expect(lista).toContainText("Reunião de pais do 2º ano");
  await demo.destacar(lista, "A lista traz a reunião do conselho de ontem e a de pais, daqui a três semanas.", 3.5);

  // Cena 2 — A reunião de ontem.
  await demo.cena("A reunião do conselho", "A pauta e o que aconteceu");
  await demo.clicar(lista.locator(`a[href="/gestor/reunioes/${reuniao_id}"]`).first(), "Ela abre a reunião do conselho.");
  const detalhe = page.locator('[data-tour="reuniao-detalhe"]');
  await expect(detalhe).toContainText("Sala de leitura");
  await expect(detalhe).toContainText("A prestação de contas do PDDE");
  await demo.destacar(detalhe.locator('[data-tour="reuniao-resumo"]'), "A reunião ainda está agendada: a data, o local e a pauta estão aqui.", 3);
  await demo.clicar(page.getByRole("button", { name: "Marcar como realizada" }), "A reunião aconteceu: ela marca como realizada.");
  await expect(detalhe.locator('[data-tour="reuniao-resumo"]')).toContainText("Realizada");

  // Cena 3 — A ata.
  await demo.cena("A ata", "O que ficou decidido, quem assume e até quando");
  const ata = page.locator('[data-tour="reuniao-ata"]');
  await ata.scrollIntoViewIfNeeded();
  await ata.locator("textarea").fill(
    "Aprovada a prestação de contas do PDDE.\nO cantinho de leitura fica no pátio coberto; a professora Joana cuida da montagem até 30 de março.");
  demo.acao("Ela escreve a ata.");
  await demo.destacar(ata, "A ata diz o que ficou decidido, quem assume e até quando.", 3.5);
  await demo.clicar(ata.getByRole("button", { name: "Salvar ata" }), "E salva a ata.");
  await expect(page.getByText("Ata salva", { exact: false }).first()).toBeVisible();
  const mural = page.getByTestId("reuniao-mural");
  await expect(mural).toContainText("A ata acima nunca é publicada");
  await demo.destacar(mural, "A ata nunca vai ao Mural. Para a comunidade, ela escreve as deliberações à parte, se quiser.", 4);
  await demo.pausa(1);
});
