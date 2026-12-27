// e2e/demo/ranking-rede-estadual.spec.js
//
// Demo (#1085, ET-01): a rede estadual de cada município no ranking de
// redes. No ensino médio, a rede municipal quase não tem redes; a tela
// aponta a estadual, e o ranking compara a rede do estado em cada município,
// com a mesma regra da municipal. Dados fictícios do seed: cinco municípios
// da UF "ZZ", de 10 a 20 mil habitantes (o filtro de porte deixa só eles).
import { test, expect } from "./lib/demo.js";

const RECORTE = "/ranking?aba=redes&indicador=ideb_ensino_medio&nacional=1&porte=10_20mil";

test("ranking-rede-estadual @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Ranking de redes: a rede estadual em cada município",
    descricao:
      "Quem acompanha o ensino médio compara a rede estadual de cada município: a tela aponta a rede do estado quando a municipal quase não tem a etapa, e o ranking usa a mesma regra das redes municipais.",
    funcionalidade: "Ranking de escolas",
    publicos: ["controle", "academia", "terceiro setor"],
  });

  // Cena 1 — O ensino médio na rede municipal.
  await demo.cena("O ensino médio no ranking de redes", "Municípios fictícios de 10 a 20 mil habitantes");
  await demo.ir(RECORTE, "A pesquisadora abre o ranking de redes pelo IDEB do ensino médio.");
  const tabela = page.getByTestId("tabela-redes");
  await expect(tabela).toContainText("Campo Alegre da Serra");
  await demo.destacar(tabela, "Na rede municipal, só uma rede entra: o ensino médio quase não é dos municípios.", 3);
  const dica = page.getByTestId("dica-rede-estadual");
  await expect(dica).toContainText("quase todo da rede estadual");
  await demo.destacar(dica, "A tela avisa: o ensino médio é quase todo da rede estadual.", 3);

  // Cena 2 — A rede estadual de cada município.
  await demo.cena("A rede estadual de cada município", "A mesma regra das redes municipais");
  await demo.clicar(page.getByTestId("ver-rede-estadual"), "Ela passa para a rede estadual de cada município.");
  await expect(tabela).toContainText("Rio das Garças");
  await expect(page.getByTestId("rede-ranking")).toHaveValue("estadual");
  await demo.destacar(page.getByTestId("rede-ranking"), "A rede escolhida fica no filtro e no endereço da página.", 2);
  await demo.destacar(tabela, "Agora entram quatro municípios, com o valor, a variação e a posição da rede do estado em cada um.", 3.5);
  await demo.destacar(page.getByTestId("nota-redes"),
    "O valor é a média simples das escolas estaduais do município, só as que funcionam no Censo; não é o IDEB oficial.", 3.5);

  // Cena 3 — Quem fica de fora, e por quê.
  await demo.cena("Quem fica de fora", "O mínimo de escolas vale para as duas redes");
  await demo.ir(`${RECORTE}&rede=estadual&destaque=9997415`, "E o município com poucas escolas estaduais?");
  const resumo = page.getByTestId("destaque-resumo");
  await expect(resumo).toContainText("só 2 escolas estaduais");
  await demo.destacar(resumo, "Porto Novo do Leste tem só 2 escolas estaduais com o IDEB: fica de fora pelo mínimo, e a tela diz isso.", 3.5);
  demo.nota("A rede estadual num município é a parte da rede do estado que fica ali: diz onde ela entrega menos, não qual governo é melhor.");
  await demo.pausa(1);
});
