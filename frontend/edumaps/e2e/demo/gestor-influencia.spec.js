// e2e/demo/gestor-influencia.spec.js
//
// Demo (#1179, rodada AI): a diretora vê, no painel, quem mora em volta da
// escola: a população, a renda do responsável, o analfabetismo e o
// saneamento do entorno, no raio de 1 km e nos outros, com o aviso do sigilo
// do IBGE; e os três círculos no mapa. Dados fictícios do seed
// (backend/script/e2e_demo.pl, demo gestor-influencia).
import { test, expect } from "./lib/demo.js";

test("gestor-influencia @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "A área de influência: quem mora em volta da escola",
    descricao:
      "A diretora vê no painel quem mora em volta da escola (Censo 2022 do IBGE): a população, a renda do responsável, o analfabetismo e o saneamento, a até 500 m, 1 km e 2 km, com o aviso do sigilo quando falta dado. No mapa, os três círculos.",
    funcionalidade: "Área de influência",
    publicos: ["gestor", "secretaria"],
  });

  // Cena 1 — A seção.
  await demo.cena("Quem mora em volta da escola", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  await page.locator("#entorno").scrollIntoViewIfNeeded();
  await demo.clicar(page.getByRole("button", { name: /Escolas parecidas e o entorno/ }), "Ela abre o entorno da escola.");
  const bloco = page.getByTestId("influencia-entorno");
  await bloco.scrollIntoViewIfNeeded();
  const frase = page.getByTestId("influencia-frase");
  await expect(frase).toContainText("A até 1 km da escola, moram cerca de 7.310 pessoas");
  await demo.destacar(frase, "A resposta vem no alto: a até um quilômetro, quantas pessoas moram, a renda média do responsável e a parte dos domicílios sem água da rede.", 5);

  // Cena 2 — As leituras.
  await demo.cena("O bairro em números", "Censo 2022 do IBGE");
  await demo.destacar(page.getByTestId("influencia-leituras"), "Seis números do bairro: a renda, quem não sabe ler e escrever, a água, o esgoto, o lixo e o banheiro.", 5);
  await demo.destacar(page.getByTestId("influencia-sigilo"), "Parte do entorno está sem dado, por sigilo do IBGE: a tela avisa, em vez de contar como zero.", 4);

  // Cena 3 — Outro raio.
  await demo.cena("Mais perto, mais longe", "500 m, 1 km, 2 km");
  await demo.clicar(page.getByTestId("influencia-raio-500"), "Ela olha só a vizinhança, a até quinhentos metros.");
  await expect(frase).toContainText("A até 500 m da escola, moram cerca de 2.140 pessoas");
  await demo.destacar(frase, "Na vizinhança, a renda é menor e falta mais água da rede.", 3.5);

  // Cena 4 — O mapa.
  await demo.cena("No mapa", "Os três círculos");
  const prov = page.getByTestId("influencia-proveniencia");
  await prov.scrollIntoViewIfNeeded();
  await demo.destacar(page.locator("#influencia .leaflet-container").first(), "No mapa, a escola e os três círculos, que dá para ligar e desligar na legenda.", 3.5);
  await demo.destacar(prov, "E quando a área foi calculada, com que dados.", 3);
  await demo.pausa(1);
});
