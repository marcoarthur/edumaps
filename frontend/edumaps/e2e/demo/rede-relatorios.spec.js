// e2e/demo/rede-relatorios.spec.js
//
// Demo (#1092, RT-03): a técnica da secretaria gera a EDA do município pela
// conta da rede: escolhe o município entre os da rede, gera o relatório em
// capítulos (sem o "Minha escola", que é do gestor), salva e o reencontra em
// "Meus relatórios". @analytics: o relatório sai do serviço R do Docker local,
// com dados públicos reais, e o texto é redigido pelo modelo local (Ollama).
import { test, expect } from "./lib/demo.js";

test("rede-relatorios @demo @analytics", async ({ demo, page }) => {
  test.setTimeout(420_000);
  demo.meta({
    titulo: "A EDA do município pela conta da rede",
    descricao:
      "A técnica da secretaria de educação gera, pela conta da rede, o relatório exploratório do município: as redes, os professores e o IDEB da edição mais recente, em capítulos, com as fontes. Ela salva o relatório para levar ao plano e ao conselho.",
    funcionalidade: "Relatórios do território",
    publicos: ["secretaria"],
  });

  // Cena 1 — Onde fica.
  await demo.cena("Os relatórios na conta da rede", "Secretaria (demonstração), dados públicos reais");
  await demo.ir("/rede", "A técnica da secretaria entra com a conta da rede.");
  await demo.clicar(page.getByTestId("link-rede-relatorios"), "E abre os relatórios do território.");
  await expect(page.getByTestId("relatorio-form")).toBeVisible();

  // Cena 2 — O recorte.
  await demo.cena("A EDA do município", "Sem escola: o recorte é o município da rede");
  await demo.clicar(page.getByRole("radio", { name: /EDA do município/ }), "Ela escolhe a EDA do município, o relatório em capítulos.");
  const nivel = page.getByRole("radiogroup", { name: "Nível do recorte" });
  await expect(nivel.getByRole("radio", { name: "Escola" })).toHaveCount(0);
  const municipio = page.getByTestId("vinculo-municipio");
  await demo.destacar(municipio, "A rede tem dois municípios; o primeiro já vem escolhido.", 2);
  await municipio.selectOption({ label: "Ubatuba (SP)" });
  await demo.destacar(municipio, "Ela troca para Ubatuba.", 1.5);

  // Cena 3 — O relatório.
  await demo.cena("O relatório em capítulos", "Redes, professores e o IDEB 2025");
  await demo.clicar(page.getByRole("button", { name: "Gerar relatório" }), "E gera o relatório.");
  const relatorio = page.getByTestId("relatorio-view");
  await expect(relatorio).toBeVisible({ timeout: 300_000 });
  await demo.destacar(page.getByTestId("relatorio-sumario"), "O sumário lista os capítulos.", 2);
  await expect(page.getByTestId("relatorio-capitulo").filter({ hasText: "Minha escola" })).toHaveCount(0);
  const redes = page.getByTestId("relatorio-capitulo").first();
  await demo.destacar(redes, "As redes do município, com o IDEB oficial de cada uma e a edição.", 2.5);
  const ideb = page.getByTestId("relatorio-capitulo").filter({ hasText: "IDEB" }).first();
  await demo.destacar(ideb, "O IDEB da edição mais recente, a de 2025, com o oficial da rede ao lado da média das escolas.", 2.5);
  await demo.destacar(page.getByTestId("relatorio-fontes"), "As fontes de cada número ficam no rodapé.", 2);

  // Cena 4 — Guardar.
  await demo.cena("Salvar e reencontrar", "Os salvos são só da conta");
  await demo.clicar(page.getByRole("button", { name: "Salvar relatório" }), "Ela salva o relatório.");
  await expect(page.getByTestId("relatorio-salvo")).toBeVisible();
  await demo.clicar(page.getByRole("link", { name: "Ver meus relatórios" }), "E o encontra em Meus relatórios, para levar ao plano e ao conselho.");
  await demo.destacar(page.getByTestId("salvos-tabela"), "O relatório salvo, com a data em que foi gerado.", 2);
  demo.nota("O relatório usa só dados públicos. A conta da rede não gera relatórios por escola, e o capítulo \"Minha escola\" é só do gestor.");
  await demo.pausa(1);
});
