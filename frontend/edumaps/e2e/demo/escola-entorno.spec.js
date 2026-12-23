// e2e/demo/escola-entorno.spec.js
//
// Demo (#1028, #1040): os equipamentos em volta da escola e a confiabilidade
// do mapa. A diretora vê no painel o que há no entorno (pontos de ônibus,
// posto de saúde, biblioteca) e o aviso de quanto o mapa em volta está
// preenchido: com pouca via mapeada, a falta de um equipamento pode ser
// falta de mapa. O entorno do seed já foi buscado; o vídeo não consulta o
// serviço de mapas. Dados fictícios.
import { test, expect } from "./lib/demo.js";

test("escola-entorno @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "O entorno da escola: os equipamentos e a confiabilidade do mapa",
    descricao:
      "A diretora vê no painel os equipamentos públicos em volta da escola, no mapa e por categoria, e o aviso da confiabilidade do mapa: com pouca via mapeada em volta, a falta de um equipamento pode ser falta de mapa, não do equipamento.",
    funcionalidade: "Equipamentos no entorno",
    publicos: ["gestor"],
  });

  // Cena 1 — O entorno.
  await demo.cena("O que há em volta da escola", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  const secao = page.locator("#entorno").or(page.locator("section").filter({ has: page.getByRole("heading", { name: "Escolas parecidas e o entorno" }) })).first();
  await secao.scrollIntoViewIfNeeded();
  await demo.clicar(page.getByRole("button", { name: /Escolas parecidas e o entorno/ }), "Ela abre o entorno da escola.");
  const titulo = page.getByRole("heading", { name: /Equipamentos encontrados \(6\)/ });
  await expect(titulo).toBeVisible();
  await demo.destacar(page.getByRole("heading", { name: "Equipamentos no entorno (OSM)" }), "Os equipamentos públicos num raio de um quilômetro, do OpenStreetMap.", 2.5);
  await demo.destacar(titulo, "Seis equipamentos: dois pontos de ônibus, um posto de saúde, uma farmácia, uma biblioteca e uma creche.", 3);

  // Cena 2 — A confiabilidade do mapa.
  await demo.cena("A confiabilidade do mapa", "Pouca via mapeada em volta");
  const conf = page.getByTestId("osm-confiabilidade");
  await expect(conf).toHaveAttribute("data-nivel", "baixa");
  await demo.destacar(conf, "O aviso: há pouca via mapeada em volta da escola. A falta de um equipamento pode ser falta de mapa, não do equipamento.", 4);
  await demo.destacar(page.getByTestId("osm-medir-vias"), "As vias são medidas na busca, com esta opção marcada; o raio fica entre 500 metros e 1 quilômetro.", 3);
  demo.nota("O mapa de fundo é ilustrativo, desenhado pelo demo (um bairro fictício): o vídeo não baixa mapas. Os equipamentos e o raio são os da tela.");
  await demo.pausa(1);
});
