// e2e/demo/gestor-plano.spec.js
//
// Demo (#1155, rodada DO): a diretora acompanha o plano de gestão: o
// andamento da meta, as ações atrasadas e as da semana, e o relatório para a
// secretaria e o conselho. Dados fictícios do seed (backend/script/e2e_demo.pl,
// demo gestor-plano), com as datas relativas ao dia da gravação.
import { test, expect } from "./lib/demo.js";

test("gestor-plano @demo", async ({ demo, page }) => {
  const { escola, plano_id } = demo.seed;
  demo.meta({
    titulo: "O plano de gestão acompanhado: a meta, os prazos e o relatório",
    descricao:
      "A diretora abre o plano de gestão da escola: o andamento da meta medida, as ações concluídas, a atrasada e a que vence na semana, e o relatório que a secretaria lê. O plano é da escola; a secretaria só lê.",
    funcionalidade: "Planos de gestão acompanháveis",
    publicos: ["gestor", "secretaria"],
  });

  // Cena 1 — Os planos.
  await demo.cena("O plano de gestão", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/planos", "A diretora abre os planos de gestão da escola.");
  const lista = page.locator('[data-tour="planos-lista"]');
  await expect(lista).toContainText("Plano de gestão 2025");
  await demo.clicar(lista.locator(`a[href="/gestor/planos/${plano_id}"]`).first(), "Ela abre o plano em vigor.");

  // Cena 2 — O andamento e os prazos.
  await demo.cena("Como vai o plano?", "A meta medida e os prazos");
  const resumo = page.locator('[data-tour="plano-resumo"]');
  await expect(resumo).toContainText("ação(ões) concluída(s)");
  await demo.destacar(resumo, "O resumo diz o andamento da meta medida, quantas ações estão concluídas e quantas atrasaram.", 4);
  const prazos = page.locator('[data-tour="plano-prazos"]');
  await expect(prazos).toContainText("Comprar os livros do cantinho de leitura");
  await expect(prazos).toContainText("Ler com as famílias no sábado letivo");
  await demo.destacar(prazos, "No alto, a ação atrasada e a que vence nos próximos sete dias, com o responsável.", 4);
  const objetivos = page.locator('[data-tour="plano-objetivos"]');
  await objetivos.scrollIntoViewIfNeeded();
  await expect(objetivos).toContainText("Ler com fluência até o 3º ano");
  await demo.destacar(objetivos, "Cada objetivo traz a meta, da linha de base ao alvo, com as medições e as ações.", 3.5);

  // Cena 3 — O relatório.
  await demo.cena("O relatório", "Para a secretaria e o conselho");
  await demo.clicar(page.locator('[data-tour="plano-relatorio"]'), "Ela abre o relatório do plano.");
  await expect(page).toHaveURL(new RegExp(`/gestor/planos/${plano_id}/relatorio`));
  const quem = page.getByLabel("Quem vê o relatório");
  await expect(quem).toBeVisible();
  await demo.destacar(quem, "Se a secretaria usa o EduMaps, ela lê este relatório; quem edita o plano é a escola.", 3.5);
  await demo.pausa(1);
});
