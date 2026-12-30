// e2e/demo/analises-busca.spec.js
//
// Demo (#1126, rodada BA, BA-01): "onde o EduMaps responde sobre
// temporários?". Na página Análises, a busca pela pergunta acha a seção certa
// dentro de uma análise, e o link abre a seção recolhida. Sem login.
import { test, expect } from "./lib/demo.js";

test("analises-busca @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Achar a análise pela pergunta",
    descricao:
      "Na página Análises, a pessoa escreve o assunto (temporários, Fundeb, PDDE) e vê as perguntas que o EduMaps responde, uma por seção de cada análise. O link leva direto à seção e a abre, mesmo recolhida.",
    funcionalidade: "Busca de análises",
    publicos: ["secretaria", "pesquisa", "controle", "imprensa"],
  });

  await demo.cena("Onde está a resposta?", "A página Análises, sem login");
  await demo.ir("/analises", "A pesquisadora abre as análises do EduMaps.");
  await demo.digitar(page.getByTestId("analises-termo"), "temporários", "Ela escreve o assunto: temporários.");
  const resultado = page.getByTestId("analises-resultado").filter({ hasText: "de cada rede é efetivo" });
  await expect(resultado).toHaveCount(1);
  await demo.destacar(page.getByTestId("analises-resultados"),
    "A busca mostra as perguntas que falam disso: os efetivos de cada rede ao lado da referência do PNE, o mapa da UF dos efetivos e a folha por escola na base de análise.", 5);

  // #1143 (rodada BC): a pergunta que abre a página já no filtro
  await demo.digitar(page.getByTestId("analises-termo"), "efetivos mapa", "Ela quer ver no mapa.");
  const mapa = page.getByTestId("analises-resultado");
  await expect(mapa).toHaveCount(1);
  await expect(mapa).toHaveAttribute("href", "/uf/mapa?indicador=magisterio_efetivo");
  await demo.destacar(mapa, "Uma pergunta só: o mapa da UF, que abre já no magistério efetivo da rede municipal.", 3.5);

  await demo.digitar(page.getByTestId("analises-termo"), "fundeb 70", "Outra pergunta: o Fundeb na remuneração.");
  await expect(page.getByTestId("analises-resultado")).toHaveCount(1);
  await demo.destacar(page.getByTestId("analises-resultado").first(),
    "Os setenta por cento do Fundeb estão numa seção da comparação das redes da UF, que antes não aparecia aqui.", 3.5);

  await demo.digitar(page.getByTestId("analises-termo"), "temporários", "Ela volta aos temporários.");
  await demo.clicar(page.getByTestId("analises-resultado").filter({ hasText: "de cada rede é efetivo" }), "E abre a pergunta dos efetivos de cada rede.");
  await expect(page).toHaveURL(/comparar-redes\??#efetivos$/);
  await page.getByTestId("filtro-uf").selectOption("SP");
  demo.nota("Ela escolhe a UF.");
  const secao = page.getByTestId("secao-efetivos");
  await expect(secao.getByTestId("efetivos-redes")).toBeVisible();
  await demo.destacar(secao, "A seção dos efetivos já vem aberta, sem procurar entre as outras seções recolhidas da página.", 4);
  await demo.pausa(1);
});
