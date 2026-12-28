// e2e/demo/mercado-escola-sem-coordenada.spec.js
//
// Demo (#1088, MV-02): a escola privada sem coordenada no Censo. Em vez de
// parar em "sem o ponto, não há como medir o entorno", o mercado da escola
// leva ao mapa do município; o mantenedor clica onde a escola fica, e a
// leitura em volta do ponto tira a escola dos concorrentes e põe a unidade
// irmã à parte. Dados fictícios do seed: Colégio Horizonte, em Serra do Sol
// (UF "ZZ"), no centro do município.
import { test, expect } from "./lib/demo.js";

test("mercado-escola-sem-coordenada @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "O mercado da escola sem coordenada no Censo",
    descricao:
      "Uma em cada três escolas privadas não tem a coordenada no Censo. O mantenedor marca no mapa onde a escola fica e vê o mercado em volta dela, com a unidade da mesma mantenedora à parte.",
    funcionalidade: "Mercado em volta da escola",
    publicos: ["rede privada"],
  });

  // Cena 1 — O mercado da escola sem coordenada.
  await demo.cena("O mercado da escola", "Colégio Horizonte (dados fictícios)");
  await demo.ir("/escola/mercado?inep=60974121", "O mantenedor abre o mercado em volta da escola.");
  const aviso = page.getByTestId("sem-coordenada");
  await expect(aviso).toContainText("não tem coordenada no Censo Escolar");
  await demo.destacar(aviso, "A escola não tem a coordenada no Censo: acontece com uma em cada três privadas.", 3);
  await demo.clicar(page.getByTestId("link-marcar-escola"), "Em vez de parar aqui, ele marca no mapa onde a escola fica.");

  // Cena 2 — Marcar o lugar no mapa.
  await demo.cena("Marcar onde a escola fica", "O mapa do município da escola");
  const faixa = page.getByTestId("marcar-escola");
  await expect(faixa).toBeVisible();
  await demo.destacar(faixa, "O mapa abre no município da escola, com a instrução.", 3);
  const mapa = page.getByTestId("mercado-ponto-mapa");
  await expect(page.getByTestId("legenda-camada")).toBeVisible();
  const caixa = await mapa.boundingBox();
  await demo.pausa(1);
  await page.mouse.click(caixa.x + caixa.width / 2, caixa.y + caixa.height / 2);
  await expect(page.getByTestId("ponto-municipio")).toContainText("Serra do Sol");
  await expect(faixa).toContainText("Colégio Horizonte não tem coordenada");

  // Cena 3 — A leitura em volta do ponto.
  await demo.cena("O mercado em volta da escola", "A mesma leitura, sem ela entre os concorrentes");
  const demanda = page.getByTestId("texto-demanda");
  await demanda.scrollIntoViewIfNeeded();
  await demo.destacar(demanda, "Quem mora em volta do lugar marcado.", 3);
  const irmas = page.getByText(/mesma mantenedora fica à parte/);
  await expect(irmas).toBeVisible();
  await demo.destacar(irmas, "A Unidade Sul, da mesma mantenedora, fica à parte; os concorrentes são as outras privadas.", 3.5);
  demo.nota("O ponto fica só no endereço da página: o EduMaps não grava nem corrige o Censo.");
  await demo.pausa(1);
});
