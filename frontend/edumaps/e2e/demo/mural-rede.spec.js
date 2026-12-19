// e2e/demo/mural-rede.spec.js
//
// Demo (#975): a secretaria vê o Mural das escolas da rede, decide a fila das
// fotos (#985), suspende o de uma escola (sai do ar na hora, nada é apagado),
// retoma e liga o modo período eleitoral com as datas sugeridas. Dados
// fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("mural-rede @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "Mural Público: o que a secretaria vê e faz no Mural das escolas",
    descricao:
      "A secretaria de educação vê o Mural Público das escolas da rede, decide primeiro a fila das fotos com pedido de retirada, suspende o de uma escola com o motivo interno (sai do ar na hora e nada é apagado), retoma e liga o modo período eleitoral com as datas que o EduMaps sugere.",
    funcionalidade: "Mural Público da Escola: a rede",
    publicos: ["secretaria"],
  });
  const secao = page.locator("section").filter({ has: page.getByRole("heading", { name: "Mural Público das escolas" }) });
  const linha = secao.getByRole("row").filter({ hasText: escola });

  // Cena 1 — O Mural das escolas.
  await demo.cena("O Mural das escolas da rede", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede", "A técnica da secretaria abre o painel da rede.");
  // #1011: a frase do alto aponta a fila e leva à página do Mural
  const avisoFila = page.getByTestId("resposta-item").filter({ hasText: "fotos do Mural" });
  await demo.destacar(avisoFila, "No alto, o painel diz que há fotos do Mural esperando decisão.", 2.5);
  await demo.clicar(avisoFila.getByRole("link", { name: "Ver a fila" }), "Ela clica em Ver a fila.");
  await expect(secao.getByTestId("mural-totais")).toContainText("2 publicações");
  await demo.destacar(secao.getByTestId("mural-totais"), "Quantas escolas têm o Mural e quantas publicações a rede tem.", 2.5);
  await demo.destacar(linha, "A Escola Municipal Ipê Amarelo, com 2 publicações, no ar.", 2);

  // Cena 2 — A fila das fotos (#985).
  await demo.cena("A fila das fotos", "Primeiro o que precisa de decisão");
  const fila = secao.getByTestId("mural-fila");
  await expect(fila.getByTestId("mural-foto")).toHaveCount(2);
  await demo.destacar(fila, "No alto ficam só as fotos fora do ar ou com pedido de retirada, o pedido mais antigo primeiro.", 3);
  const horta = fila.getByTestId("mural-foto").filter({ hasText: "horta" });
  await demo.destacar(horta, "A foto da horta saiu do ar com um pedido: aparece uma criança. A escola revisa, e a secretaria também pode retirar.", 2.5);
  const quadra = fila.getByTestId("mural-foto").filter({ hasText: "quadra" });
  await demo.destacar(quadra, "A foto da quadra a escola já revisou: segue no ar, com um pedido novo.", 2.5);
  await demo.clicar(quadra.getByRole("button", { name: "Manter a foto" }), "A foto só mostra a quadra. A técnica mantém a foto.");
  await expect(fila.getByTestId("mural-foto")).toHaveCount(1);
  const fotosEscola = secao.getByTestId("mural-fotos-escola").filter({ hasText: escola });
  await demo.destacar(fotosEscola, "As outras fotos ficam por escola, sem carregar a rede inteira.", 2);
  await demo.clicar(fotosEscola.getByRole("button", { name: "Ver as fotos desta escola" }), "Ela abre as fotos da escola.");
  await expect(fotosEscola.getByTestId("mural-foto")).toHaveCount(3);
  await demo.destacar(fotosEscola, "A fachada, a horta e a quadra, cada uma com a sua situação.", 2.5);
  await demo.clicar(fotosEscola.getByRole("button", { name: "Fechar" }), "E fecha.");

  // Cena 3 — Suspender uma escola.
  await demo.cena("Suspender o Mural de uma escola", "Sai do ar na hora; nada é apagado");
  await demo.clicar(linha.getByRole("button", { name: /Suspender o Mural de/ }), "Clica em Suspender, na linha da escola.");
  const form = secao.getByTestId("mural-suspender-form");
  await demo.digitar(form.locator("textarea"), "Revisão das publicações a pedido do conselho escolar.", "Escreve o motivo, que é interno e não aparece na página.");
  await demo.clicar(form.getByRole("button", { name: "Suspender", exact: true }), "Confirma a suspensão.");
  await expect(linha).toContainText("Revisão das publicações");
  await demo.destacar(linha, "A escola aparece como suspensa, com o motivo.", 2);
  await demo.ir(`/mural/${inep}`, "Na página pública da escola, o Mural está fora do ar.");
  await expect(page.locator(".fora-do-ar")).toBeVisible();
  await demo.destacar(page.locator(".fora-do-ar"), "A família vê o aviso de que o Mural está fora do ar; as publicações não aparecem.", 2.5);

  // Cena 4 — Retomar.
  await demo.cena("Retomar", "As publicações voltam como estavam");
  await demo.ir("/rede/mural", "Volta à página do Mural das escolas.");
  await demo.clicar(linha.getByRole("button", { name: "Retomar" }), "Clica em Retomar.");
  await expect(linha).toContainText("no ar");
  await demo.destacar(linha, "A escola volta ao ar, com as mesmas publicações.", 1.5);

  // Cena 5 — O período eleitoral.
  await demo.cena("O modo período eleitoral", "A critério da rede, com as datas sugeridas");
  const periodo = secao.getByRole("group", { name: "Modo período eleitoral" });
  await demo.destacar(periodo, "O EduMaps sugere as datas do período eleitoral da próxima eleição municipal; quem liga é a rede.", 3.5);
  demo.nota("Destacar a frase sobre o jurídico: se o Mural é publicidade institucional, a rede confirma com o jurídico dela.");
  await demo.clicar(periodo.getByRole("button", { name: "Ligar o modo período eleitoral" }), "Liga o modo período eleitoral com as datas sugeridas.");
  await expect(periodo.getByTestId("mural-periodo")).toContainText("Agendado");
  await demo.destacar(periodo.getByTestId("mural-periodo"), "O período fica agendado: nessas datas, o Mural das escolas da rede sai do ar.", 3);

  // Cena 6 — #1004 (GM-03): o conselho vê os pedidos de retirada do ano.
  await demo.cena("O conselho vê as retiradas", "No documento da rede para o conselho");
  await demo.ir("/rede/documento?para=conselho", "A secretaria abre o documento da rede para o conselho.");
  const mural = page.getByTestId("doc-mural");
  await expect(mural.getByRole("table")).toBeVisible();
  await mural.scrollIntoViewIfNeeded();
  await demo.destacar(mural, "As fotos do Mural: quantos pedidos de retirada chegaram no ano e o que foi decidido, pela escola ou pela secretaria.", 4);
  demo.nota("Só os totais da rede: nunca a escola, o texto do pedido ou a foto.");
  await demo.pausa(1);
});
