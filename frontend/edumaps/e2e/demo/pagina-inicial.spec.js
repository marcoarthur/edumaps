// e2e/demo/pagina-inicial.spec.js
//
// Demo (#1183, rodada HI): a página inicial entra pela pergunta de cada
// público. A família procura a escola pelo nome ali mesmo e abre o painel
// público; a diretora vê que cria a conta na hora; a secretaria, como tem a
// conta da rede; o terceiro setor, onde as redes mais precisam. Escola real
// do banco de fixtures (dados públicos do Censo), sem login.
import { test, expect } from "./lib/demo.js";

test("pagina-inicial @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "A página inicial: cada público pela sua pergunta",
    descricao:
      "A página inicial pergunta o que a pessoa quer saber. A família procura a escola pelo nome ali mesmo; a diretora cria a conta da escola; a secretaria vê como ter a conta da rede; o terceiro setor, onde as redes mais precisam.",
    funcionalidade: "Página inicial por público",
    publicos: ["comunidade", "gestor", "secretaria", "controle", "pesquisa"],
  });

  // Cena 1 — A pergunta.
  await demo.cena("O que você quer saber?", "Uma entrada por público");
  await demo.ir("/", "A página inicial do EduMaps.");
  await demo.destacar(page.getByRole("heading", { level: 1 }), "Ela começa pela pergunta, não pelo nome da ferramenta.", 3);

  // Cena 2 — A escola pelo nome.
  await demo.cena("Como está esta escola?", "Pelo nome, ali mesmo");
  await demo.digitar(page.getByRole("combobox"), "Signorini", "Uma mãe digita parte do nome da escola do filho.");
  const opcao = page.getByRole("option", { name: /signorini/i }).first();
  await expect(opcao).toBeVisible({ timeout: 20_000 });
  await demo.destacar(opcao, "A sugestão traz o município, a UF e a rede.", 3);
  await demo.clicar(opcao, "Ela escolhe a escola.");
  await expect(page).toHaveURL(/\/escola\/panel\?inep=35457197/, { timeout: 20_000 });
  await demo.destacar(page.getByRole("heading", { level: 1 }), "E chega ao painel público da escola, sem login.", 3);

  // Cena 3 — As outras entradas.
  await demo.cena("Quem dirige, quem cuida da rede, quem atua", "O próximo passo de cada um");
  await demo.ir("/", "De volta à página inicial.");
  await demo.destacar(page.getByRole("link", { name: "Criar a conta da escola" }), "A diretora sem conta vê que cria a conta da escola na hora.", 3);
  await page.getByTestId("publico-rede").scrollIntoViewIfNeeded();
  await demo.destacar(page.getByTestId("publico-rede"), "A secretaria lê quem abre a conta da rede, e já pode ver a rede do município sem conta.", 4);
  await page.getByTestId("publico-pesquisar").scrollIntoViewIfNeeded();
  await demo.destacar(page.getByTestId("publico-pesquisar"), "Universidades, institutos e o terceiro setor: a base de dados, as análises e onde as redes mais precisam.", 4);
  await demo.pausa(1);
});
