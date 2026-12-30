// e2e/demo/base-roteiro.spec.js
//
// Demo (#1145, rodada TM): a pesquisadora abre a base de análise e percorre o
// roteiro pelo "?" do menu. Página pública, sem login; o catálogo é o do banco
// de fixtures (o número de escolas é do recorte, e o vídeo diz isso).
import { test, expect } from "./lib/demo.js";

test("base-roteiro @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "A ajuda guiada da base de análise",
    descricao:
      "A pesquisadora abre a base de análise e a ajuda guiada pelo botão de interrogação do menu. O roteiro mostra o recorte, os indicadores, onde ler a cobertura da folha e o dicionário das colunas.",
    funcionalidade: "Ajuda guiada interativa",
    publicos: ["pesquisa"],
  });

  await demo.cena("A base de análise", "Pública, sem login");
  await demo.ir("/base-analise?uf=SP", "A pesquisadora abre a base de análise, já em São Paulo.");
  await expect(page.locator('[data-tour="base-recorte"]')).toBeVisible({ timeout: 20_000 });
  demo.nota("O banco deste vídeo tem só parte das escolas do país: os totais são desse recorte.");
  await demo.clicar(page.getByTestId("botao-ajuda-guiada"), "Ela abre a ajuda guiada pelo botão de interrogação do menu.");
  const balao = page.locator(".edumaps-tour");
  const proximo = page.getByRole("button", { name: /Próximo/ });
  for (const [titulo, fala] of [
    ["Uma linha por escola", "O roteiro começa pelo que é a base: uma linha por escola."],
    ["1. O recorte", "O recorte: a UF, o município e a rede, com quantas escolas entram."],
    ["2. Os indicadores", "Os blocos de indicadores; no da folha, a cobertura vem antes de baixar."],
  ]) {
    await expect(balao).toContainText(titulo);
    await demo.destacar(balao, fala, 3);
    await demo.clicar(proximo, "Ela avança.");
  }
  await expect(balao).toContainText("3. Baixar, com o dicionário");
  await demo.destacar(balao, "Por fim, o arquivo com os anos no nome e o dicionário de cada coluna.", 3.5);
  await demo.pausa(1);
});
