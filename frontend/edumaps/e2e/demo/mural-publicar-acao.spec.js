// e2e/demo/mural-publicar-acao.spec.js
//
// Demo (#974): a diretora publica uma ação do plano de gestão no Mural Público
// e a vê na página aberta da escola. Valida o fluxo e grava o vídeo.
// Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("mural-publicar-acao @demo", async ({ demo, page }) => {
  const { inep, escola, plano_id: plano, acao_id: acao } = demo.seed;
  demo.meta({
    titulo: "Mural Público: como publicar uma ação do plano de gestão",
    descricao:
      "A diretora publica no Mural Público uma ação do plano de gestão da escola. A prévia mostra o que vai a público e o que nunca vai, como o nome da responsável, o custo e o fornecedor. Depois, a ação aparece na página aberta da escola.",
    funcionalidade: "Mural Público da Escola: publicação a partir da gestão",
    publicos: ["gestor", "secretaria"],
  });

  // Cena 1 — Contexto: o painel da escola, com a diretora logada.
  await demo.cena("O painel da escola", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  const contador = page.getByTestId("mural-contador");
  await expect(contador).toContainText("0");
  await demo.destacar(contador, "O cartão do Mural Público mostra que a escola ainda não publicou nada.");
  demo.nota("Pausa no cartão do Mural: o ponto de partida é zero publicações.");

  // Cena 2 — A ação principal: publicar uma ação do plano.
  await demo.cena("Publicar uma ação do plano", "Pela tela do próprio plano de gestão");
  await demo.ir(`/gestor/planos/${plano}`, "Ela abre o plano de gestão de 2025.");
  const bloco = page.getByTestId(`mural-acao-${acao}`);
  await demo.clicar(bloco.getByRole("button", { name: /Mural: / }), 'Na ação "Montar o cantinho de leitura no pátio", clica em "Publicar no Mural".');

  const previa = bloco.getByTestId("mural-previa");
  await expect(previa).toContainText("Montar o cantinho de leitura no pátio");
  await expect(previa).not.toContainText("Joana Lima");
  await expect(previa).not.toContainText("Livraria");
  await demo.destacar(previa, "A prévia mostra como a ação fica na página pública: o título, a situação, o prazo, o plano e a meta.", 3.5);
  demo.nota("Pausa longa na prévia: é a cena que tira o medo. Destacar que o nome da responsável, o custo, o fornecedor e a nota fiscal não aparecem.");

  await demo.digitar(bloco.getByPlaceholder("Ex.: Coordenação pedagógica"), "Coordenação pedagógica", "No lugar do nome da responsável, vai o cargo: Coordenação pedagógica.");
  await demo.digitar(bloco.locator("textarea").first(), "Um canto com livros e almofadas para ler no recreio.", "Ela escreve um resumo para as famílias.");
  await demo.clicar(bloco.getByRole("button", { name: /Salvar e ver a prévia/ }), "Salva e confere a prévia de novo.");
  await expect(previa).toContainText("Coordenação pedagógica");
  await demo.destacar(previa, "A prévia agora traz o cargo e o resumo.", 2);

  await demo.clicar(bloco.getByRole("button", { name: "Publicar no Mural", exact: true }), 'Clica em "Publicar no Mural".');
  await demo.destacar(bloco.getByText("Publicar? Fica aberto a qualquer pessoa"), "O EduMaps pede a confirmação: a publicação fica aberta a qualquer pessoa.", 1.5);
  await demo.clicar(bloco.getByRole("button", { name: "Confirmar" }), "Confirma.");
  await expect(bloco.getByRole("button", { name: /Mural: / })).toHaveText("✓ No Mural");
  await demo.destacar(bloco.getByRole("button", { name: /Mural: / }), 'A ação passa a mostrar "✓ No Mural".');

  // Cena 3 — O resultado: a página pública, sem login.
  await demo.cena("A página pública da escola", "Aberta a qualquer pessoa, sem login");
  await demo.ir(`/mural/${inep}`, "Abre a página pública do Mural da escola.");
  const entrada = page.locator("article").filter({ hasText: "Montar o cantinho de leitura no pátio" });
  await expect(entrada).toBeVisible();
  await expect(page.locator("body")).not.toContainText("Joana Lima");
  await demo.destacar(entrada, "A ação aparece no Mural, com o cargo, o resumo e a data da publicação.", 3);
  await demo.destacar(entrada.locator(".selo"), "O selo diz que o dado é autodeclarado pela gestão da escola.", 2);
  demo.nota("Destacar o selo de dado autodeclarado.");

  // Cena 4 — Encerramento: o contador no painel.
  await demo.cena("De volta ao painel", "O Mural conta o que já foi publicado");
  await demo.ir(`/gestor/painel?inep=${inep}`, "Volta ao painel da escola.");
  await expect(contador).toContainText(/1\s*publicado/);
  await demo.destacar(contador, "O cartão do Mural mostra 1 publicação.", 2.5);
  await demo.pausa(1.5);
});
