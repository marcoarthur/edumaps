// e2e/demo/rede-pedidos.spec.js
//
// Demo (#1031, #1029): a secretaria pede uma confirmação às escolas, com o
// motivo e o prazo; o pedido aparece no calendário e nos pedidos da escola;
// a diretora responde, e a secretaria vê a resposta e o calendário da rede.
// Dados fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("rede-pedidos @demo", async ({ demo, page }) => {
  const { token, token_gestor } = demo.seed;
  demo.meta({
    titulo: "Os pedidos da rede às escolas: pedir, responder e acompanhar",
    descricao:
      "A secretaria de educação pede às escolas uma confirmação, sempre com o motivo e o prazo. O pedido aparece no calendário e na lista de pedidos da escola; a diretora responde, e a secretaria vê quem respondeu e quem está atrasada, também no calendário da rede.",
    funcionalidade: "Os pedidos da rede à escola",
    publicos: ["secretaria", "gestor"],
  });
  const entrarComo = (t, papel) =>
    page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);
  const prazo = new Date(Date.now() + 14 * 864e5).toISOString().slice(0, 10);
  const TITULO = "Confirmar o número de turmas de 2027";

  // Cena 1 — O pedido da rede.
  await demo.cena("A rede faz um pedido", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede/pedidos", "A técnica da secretaria abre os pedidos às escolas.");
  await demo.destacar(page.getByTestId("rede-pedido").filter({ hasText: "Ata da última reunião" }),
    "Já há um pedido com o prazo vencido: a ata do conselho escolar.", 2);
  await demo.clicar(page.getByRole("button", { name: /Fazer um pedido/ }), "Ela faz um pedido novo.");
  const form = page.getByTestId("pedido-novo");
  await demo.digitar(form.getByTestId("pedido-titulo"), TITULO, "O que a rede pede.");
  await demo.digitar(form.getByTestId("pedido-motivo"), "Para conferir o Censo antes do Educacenso.", "E por que precisa: o motivo vai junto do pedido.");
  await demo.clicar(form.getByLabel("uma confirmação (um texto)"), "A escola responde com um texto.");
  await form.getByTestId("pedido-prazo").fill(prazo);
  await demo.destacar(form.getByTestId("pedido-prazo"), "O prazo é de duas semanas.", 1.5);
  await demo.clicar(form.getByTestId("pedido-criar"), "E manda o pedido para todas as escolas da rede.");
  const novo = page.getByTestId("rede-pedido").filter({ hasText: TITULO });
  await expect(novo.getByTestId("rede-pedido-totais")).toContainText("0 de 1 responderam");
  await demo.destacar(novo, "O pedido aparece na lista: nenhuma escola respondeu ainda.", 2);

  // Cena 2 — A escola.
  await demo.cena("A escola vê e responde", "Escola Municipal Ipê Amarelo");
  await entrarComo(token_gestor, "gestor");
  await demo.ir("/gestor/calendario", "A diretora abre o calendário da escola.");
  const item = page.getByTestId("calendario-item").filter({ hasText: TITULO });
  await demo.destacar(item, "O prazo do pedido da secretaria está no calendário.", 2);
  await demo.ir("/gestor/pedidos", "E nos pedidos da rede, com o motivo e o prazo.");
  const pedido = page.getByTestId("pedido").filter({ hasText: TITULO });
  await demo.clicar(pedido.getByTestId("pedido-abrir"), "Ela abre o pedido para responder.");
  await demo.digitar(page.getByTestId("pedido-resposta"), "São 14 turmas, como no ano passado.", "Escreve a confirmação.");
  await demo.clicar(page.getByTestId("pedido-enviar"), "E envia a resposta.");
  await expect(page.getByText("1 pedido respondido.")).toBeVisible();
  await demo.clicar(page.getByRole("button", { name: /Respondidos/ }), "O pedido passa para os respondidos.");
  const resp = page.getByTestId("pedidos-respondidos").getByTestId("pedido").filter({ hasText: TITULO });
  await expect(resp.getByTestId("pedido-respondido")).toBeVisible();
  await demo.destacar(resp, "Com a resposta e a data.", 2);

  // Cena 3 — A rede acompanha.
  await demo.cena("A rede acompanha", "Quem respondeu e quem está atrasada");
  await entrarComo(token, "rede");
  await demo.ir("/rede/pedidos", "De volta à secretaria, os pedidos às escolas.");
  await expect(novo.getByTestId("rede-pedido-totais")).toContainText("1 de 1 responderam");
  await demo.clicar(novo.getByTestId("rede-pedido-escolas-abrir"), "Ela vê as escolas do pedido.");
  await demo.destacar(novo.getByTestId("rede-pedido-escola").first(), "A Escola Municipal Ipê Amarelo respondeu: catorze turmas.", 2.5);
  await demo.ir("/rede/calendario", "No calendário da rede, os prazos e os atrasos das escolas.");
  const prazos = page.locator("section").filter({ has: page.getByRole("heading", { name: "Os prazos da rede" }) });
  await demo.destacar(prazos.getByTestId("calendario-item").filter({ hasText: "Ata da última reunião" }),
    "O pedido da ata segue atrasado na escola.", 2);
  await demo.destacar(prazos.getByTestId("calendario-item").filter({ hasText: TITULO }), "E o pedido das turmas aparece como feito: todas as escolas responderam.", 2.5);
  demo.nota("Só a conta da escola confirmada pela secretaria vê e responde os pedidos; o conselho vê só os totais do ano.");
  await demo.pausa(1);
});
