// e2e/demo/gestor-documentos.spec.js
//
// Demo (#1161, rodada DQ): a diretora guarda o PPP da escola, envia a versão
// revista com o mesmo nome (vira a versão 2, a anterior continua baixável) e
// vê o histórico. O arquivo é um PDF mínimo gerado no teste; nada é inventado
// sobre um lugar real.
import { test, expect } from "./lib/demo.js";

// um PDF mínimo e válido, com o texto da versão
const pdf = (texto) => Buffer.from(
  `%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n` +
  `3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 300 100]>>endobj\n% ${texto}\ntrailer<</Root 1 0 R>>\n%%EOF\n`);

test("gestor-documentos @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "Documentos e planos: o PPP guardado, com as versões",
    descricao:
      "A diretora guarda o projeto político-pedagógico da escola, envia a versão revista com o mesmo nome e vê as duas versões: a anterior continua baixável. A atividade recente mostra quem mudou o quê e quando.",
    funcionalidade: "Documentos e planos escolares",
    publicos: ["gestor"],
  });

  // Cena 1 — Guardar o PPP.
  await demo.cena("O PPP da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/documentos", "A diretora abre os documentos da escola.");
  await expect(page.getByRole("heading", { name: "Documentos e planos escolares" })).toBeVisible();
  const arquivo = page.locator('input[type="file"]');
  await demo.destacar(page.locator('[data-tour="documentos-enviar"]'), "Ela envia o projeto político-pedagógico da escola.", 2.5);
  await arquivo.setInputFiles({ name: "PPP-2026.pdf", mimeType: "application/pdf", buffer: pdf("versao 1") });
  await expect(page.getByText('"PPP-2026.pdf" enviado.').first()).toBeVisible();
  const arquivos = page.locator('[data-tour="documentos-arquivos"]');
  await expect(arquivos).toContainText("PPP-2026.pdf");
  await demo.destacar(arquivos, "O PPP está guardado na pasta da escola.", 2.5);

  // Cena 2 — A versão revista.
  await demo.cena("A versão revista", "O mesmo nome vira a versão 2");
  await arquivo.setInputFiles({ name: "PPP-2026.pdf", mimeType: "application/pdf", buffer: pdf("versao 2, revista pelo conselho") });
  demo.acao("Depois da reunião do conselho, ela envia o PPP revisto, com o mesmo nome.");
  await expect(page.getByText("sobrescrito (versão 2)").first()).toBeVisible();
  await demo.clicar(page.getByRole("button", { name: "Ver versões de PPP-2026.pdf" }), "Ela abre as versões do PPP.");
  const modal = page.getByRole("heading", { name: "Versões" }).locator("xpath=ancestor::*[self::div][2]");
  await expect(page.getByText("Versão 2").first()).toBeVisible();
  await expect(page.getByText("Versão 1").first()).toBeVisible();
  await demo.destacar(modal, "As duas versões estão aqui: a anterior continua baixável.", 3.5);
  await page.keyboard.press("Escape");

  // Cena 3 — A atividade.
  await demo.cena("Quem mudou o quê", "A atividade recente");
  const atividadeBtn = page.locator('[data-tour="documentos-atividade"]');
  if (await page.getByRole("heading", { name: "Versões" }).isVisible()) {
    await page.getByRole("button", { name: /Fechar|✕/ }).first().click();
  }
  await demo.clicar(atividadeBtn, "Ela abre a atividade recente.");
  const atividade = page.getByRole("heading", { name: "🕓 Atividade recente" }).locator("xpath=..");
  await expect(atividade).toContainText("nova versão");
  await demo.destacar(atividade, "Cada mudança fica no histórico, com o autor e a data.", 3);
  await demo.pausa(1);
});
