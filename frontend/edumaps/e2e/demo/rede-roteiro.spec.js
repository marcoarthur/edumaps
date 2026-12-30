// e2e/demo/rede-roteiro.spec.js
//
// Demo (#1131, rodada TG): a técnica da secretaria, na primeira visita ao
// painel da rede, abre a ajuda guiada pelo "?" do menu e percorre o roteiro.
// Conta e rede fictícias (seed).
import { test, expect } from "./lib/demo.js";

test("rede-roteiro @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "A ajuda guiada do painel da rede",
    descricao:
      "Na primeira visita ao painel da rede, a técnica da secretaria abre a ajuda guiada pelo botão de interrogação do menu. O roteiro mostra o que pede atenção, as seções da página, as escolas e os planos e as outras páginas da rede.",
    funcionalidade: "Ajuda guiada interativa",
    publicos: ["secretaria"],
  });

  await demo.cena("O painel da rede", "Secretaria de Vila Esperança (demonstração)");
  await demo.ir("/rede", "A técnica da secretaria abre o painel da rede pela primeira vez.");
  await expect(page.locator('[data-tour="rede-resposta"]')).toBeVisible();
  await demo.clicar(page.getByTestId("botao-ajuda-guiada"), "Ela abre a ajuda guiada pelo botão de interrogação do menu.");
  const balao = page.locator(".edumaps-tour");
  const proximo = page.getByRole("button", { name: /Próximo/ });
  for (const [titulo, fala] of [
    ["O painel da sua rede", "O roteiro começa pela rede ligada à conta."],
    ["O que pede atenção", "Depois, a frase do que pede ação na rede agora."],
    ["As seções da página", "O índice leva a cada seção; as recolhidas abrem pelo título."],
    ["As escolas e os planos", "As escolas da rede, quantas usam o EduMaps e quantas têm plano."],
  ]) {
    await expect(balao).toContainText(titulo);
    await demo.destacar(balao, fala, 3);
    await demo.clicar(proximo, "Ela avança.");
  }
  await expect(balao).toContainText("As páginas da rede");
  await demo.destacar(balao, "Por fim, as páginas da rede que não cabem no painel: o calendário, os pedidos, a equipe, os relatórios.", 3.5);
  await demo.pausa(1);
});
