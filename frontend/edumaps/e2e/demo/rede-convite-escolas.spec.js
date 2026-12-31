// e2e/demo/rede-convite-escolas.spec.js
//
// Demo (#1042, #1048, #1054): a secretaria convida as diretoras. O painel da
// rede avisa do convite que venceu sem uso; na lista das escolas ela reenvia o
// convite vencido e convida várias escolas de uma vez, colando as linhas da
// planilha. Dados fictícios do seed; o e-mail da plataforma é fictício e nada
// sai do demo.
import { test, expect } from "./lib/demo.js";

test("rede-convite-escolas @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Convidar as diretoras: em lote e o convite vencido",
    descricao:
      "A secretaria de educação vê no painel da rede que um convite venceu sem uso, reenvia o link e convida várias escolas de uma vez, colando as linhas da planilha: a prévia diz quem será convidada e por que uma linha fica de fora.",
    funcionalidade: "Visão da rede (secretaria): as contas das escolas",
    publicos: ["secretaria"],
  });

  // Cena 1 — O painel avisa.
  await demo.cena("O painel da rede avisa", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede", "A técnica da secretaria abre o painel da rede.");
  const aviso = page.getByTestId("resposta-item").filter({ hasText: "venceram sem uso" }).or(
    page.getByTestId("resposta-item").filter({ hasText: "venceu sem uso" }));
  await demo.destacar(aviso, "No alto, o painel diz que um convite de escola venceu sem uso.", 2.5);
  await demo.clicar(aviso.getByRole("link", { name: "Reenviar" }), "Ela clica em Reenviar.");

  // Cena 2 — O convite vencido.
  await demo.cena("O convite vencido", "A diretora não entrou em 7 dias");
  const vencidos = page.getByTestId("contas-vencidos");
  await expect(vencidos).toContainText("1 convite com o link vencido");
  await demo.destacar(vencidos, "A lista das escolas diz quantos convites estão com o link vencido.", 2.5);
  const buriti = page.getByTestId("conta-escola").filter({ hasText: "Buriti" });
  await demo.destacar(buriti, "Na Escola Municipal Buriti, o convite saiu há nove dias e o link venceu.", 2.5);
  await demo.clicar(vencidos.getByRole("button", { name: "Reenviar a esta convidada" }), "Ela reenvia: a diretora recebe um link novo, de mais 7 dias.");
  await expect(vencidos).toContainText("1 convite reenviado");
  await demo.destacar(vencidos, "O e-mail com o link novo vai para a fila.", 2);

  // Cena 3 — Convidar várias escolas.
  await demo.cena("Convidar várias escolas de uma vez", "Colando as linhas da planilha");
  const lote = page.getByTestId("rede-convite-lote");
  await demo.clicar(lote.getByRole("button", { name: /Convidar várias escolas de uma vez/ }), "Para as outras escolas, ela abre o convite em lote.");
  await demo.digitar(lote.getByTestId("convite-lote-texto"),
    "60974002;Ana Jatobá;diretora.jatoba@exemplo.test;Diretora\n60974003;Carlos Aroeira;diretor.aroeira@exemplo.test;Diretor\n12345678;Escola de outra rede;outra@exemplo.test",
    "Cola as linhas da planilha: o INEP, o nome e o e-mail de cada diretora.");
  await demo.clicar(lote.getByRole("button", { name: "Conferir a lista" }), "E confere a lista antes de convidar.");
  const resumo = lote.getByTestId("convite-lote-resumo");
  await expect(resumo).toContainText("2 de 3");
  await demo.destacar(resumo, "Duas linhas serão convidadas; uma fica de fora.", 2);
  const fora = lote.getByTestId("convite-lote-linha").filter({ hasText: "12345678" });
  await demo.destacar(fora, "A escola da última linha não é da rede: a prévia diz por que ela fica de fora.", 2.5);
  await demo.clicar(lote.getByTestId("convite-lote-convidar"), "Ela convida as duas escolas.");
  await expect(resumo).toContainText("2 escolas convidadas");
  await demo.destacar(resumo, "As contas já nascem confirmadas pela rede, e os convites vão por e-mail. A lista colada não fica guardada.", 3);
  const jatoba = page.getByTestId("conta-escola").filter({ hasText: "Jatobá" });
  await demo.destacar(jatoba, "Na lista das escolas, a Jatobá aparece com o convite pendente.", 2);
  demo.nota("O e-mail da plataforma do demo é fictício: nenhum convite sai de verdade.");
  await demo.pausa(1);
});
