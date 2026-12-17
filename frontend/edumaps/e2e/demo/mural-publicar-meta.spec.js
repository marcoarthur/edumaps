// e2e/demo/mural-publicar-meta.spec.js
//
// Demo (#975): a diretora publica uma meta do plano, com a última medição, e
// a vê no Mural. Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("mural-publicar-meta @demo", async ({ demo, page }) => {
  const { inep, plano_id: plano, meta_id: meta } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como publicar uma meta do plano de gestão",
    descricao:
      "A diretora publica no Mural Público uma meta do plano de gestão, com a linha de base, o alvo e a última medição. As famílias acompanham o progresso da escola na página aberta.",
    funcionalidade: "Mural Público da Escola: publicação a partir da gestão",
    publicos: ["gestor", "secretaria"],
  });

  // Cena 1 — A meta no plano.
  await demo.cena("A meta no plano de gestão", "Escola Municipal Ipê Amarelo (dados fictícios)");
  await demo.ir(`/gestor/planos/${plano}`, "A diretora abre o plano de gestão de 2025.");
  const bloco = page.getByTestId(`mural-meta-${meta}`);
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Na meta "Alunos do 2º ano leitores fluentes", clica em "Publicar no Mural".');

  // Cena 2 — A prévia e a publicação.
  await demo.cena("A prévia e a publicação", "O que vai a público: a meta e a medição");
  const previa = bloco.getByTestId("mural-previa");
  await expect(previa).toContainText("Alunos do 2º ano leitores fluentes");
  await demo.destacar(previa, "A prévia mostra a meta, a linha de base, o alvo e a última medição.", 3);
  demo.nota("Pausa na prévia: a família vê de onde a escola partiu e aonde quer chegar.");
  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), 'Clica em "Publicar no Mural".');
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma a publicação.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");
  await demo.destacar(bloco.getByRole("button", { name: /Mural: / }), 'A meta passa a mostrar "✓ No Mural".');

  // Cena 3 — No Mural.
  await demo.cena("A meta na página pública", "Aberta a qualquer pessoa, sem login");
  await demo.ir(`/mural/${inep}`, "Abre a página pública do Mural da escola.");
  const entrada = page.locator("article").filter({ hasText: "Alunos do 2º ano leitores fluentes" });
  await expect(entrada).toBeVisible();
  await demo.destacar(entrada, "A meta aparece no Mural, com a data da publicação e o selo de dado autodeclarado.", 3);
  demo.nota("Destacar a medição: é o número que a família vai acompanhar.");
  await demo.pausa(1.5);
});
