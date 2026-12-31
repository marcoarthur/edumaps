// e2e/demo/rede-documento-conselho.spec.js
//
// Demo (#1060, com #1050 e #1056): a secretaria monta o documento da rede
// para o conselho. O ano de referência vale para o Mural, os pedidos e a
// autoavaliação, e o dinheiro da educação o segue quando há dado dele; sem
// dado, cada bloco mostra o último ano, e o cabeçalho diz qual. O ano que não
// acabou diz até que mês vai (#1067), e a página pública do município diz
// o mesmo, nos repasses (#1071) e no PDDE (#1075). Dados
// fictícios do seed (Vila Esperança, UF "ZZ"). A equipe na folha entra em
// contagens (#1141).
import { test, expect } from "./lib/demo.js";

test("rede-documento-conselho @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Documento para o conselho: o ano de referência e o dinheiro da educação",
    descricao:
      "A secretaria monta o documento para o conselho: o ano de referência, o dinheiro da educação que o segue (ou o último ano com dado, e o ano corrente até o mês que chegou) e a equipe na folha em contagens, com os efetivos ao lado do PNE.",
    funcionalidade: "Visão da rede (secretaria): o documento para o conselho",
    publicos: ["secretaria", "conselho"],
  });
  const cab = page.getByTestId("doc-ano-dinheiro");
  const din = page.getByTestId("doc-dinheiro");
  const fnde = din.getByRole("heading", { name: /As escolas no FNDE \(PDDE\)/ });
  const anoAtual = new Date().getFullYear();

  // Cena 1 — O documento.
  await demo.cena("O documento para o conselho", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede/documento", "A técnica da secretaria abre o documento da rede.");
  await demo.clicar(page.getByTestId("doc-modo-conselho"), "Ela escolhe o documento para o conselho.");
  await expect(page.getByTestId("doc-ano-referencia")).toContainText(String(anoAtual));
  await demo.destacar(page.getByTestId("doc-ano-referencia"),
    "O ano de referência vale para as fotos do Mural, os pedidos às escolas e a autoavaliação.", 2.5);

  // Cena 2 — O ano corrente: os repasses até o mês anterior (#1067); o resto, o último ano.
  const mes = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"][Math.max(0, new Date().getMonth() - 1)];
  await demo.cena(`O dinheiro de ${anoAtual}`, "O que já chegou e até quando");
  await expect(cab).toContainText(`os repasses de ${anoAtual} (até ${mes}`);
  await demo.destacar(cab, `Os repasses de ${anoAtual} já chegaram, até ${mes}: o cabeçalho diz até que mês. A execução e o PDDE de ${anoAtual} ainda não chegaram: ficam em 2025.`, 3.5);
  const rep = din.getByRole("table", { name: new RegExp(`^Repasses de ${anoAtual}`) });
  await expect(rep).toBeVisible();
  await demo.destacar(din.getByText(new RegExp(`rede Municipal \\(${anoAtual}, até ${mes}`)), `Os repasses federais de ${anoAtual}, por programa, até ${mes}: o ano ainda não acabou.`, 2.5);
  await expect(fnde).toContainText("exercício 2025");
  await demo.destacar(fnde, "E a situação das escolas no FNDE, no exercício de 2025.", 1.5);

  // Cena 2b — A equipe na folha (#1141): contagens, sem nomes.
  await demo.cena("A equipe na folha", "Quem o dinheiro paga, em contagens");
  const eq = page.getByTestId("doc-equipe");
  await demo.rolar(eq);
  await expect(eq).toContainText("dezembro de 2025");
  await demo.destacar(page.getByTestId("doc-equipe-aviso"), `A folha de ${anoAtual} ainda não está na base: o documento usa a mais recente, de 2025, e diz isso.`, 3);
  await demo.destacar(eq.getByRole("list"), "As pessoas nas escolas, a parte de temporários e a de efetivos ao lado da referência do PNE. Só contagens: a lista com os nomes fica na conta da rede.", 4.5);

  // Cena 3 — O ano que passou: tudo do mesmo ano.
  await demo.cena("O ano de 2024", "O dinheiro segue o ano de referência");
  const sel = page.getByTestId("doc-ano");
  await demo.destacar(sel, "Para a reunião sobre 2024, ela troca o ano de referência.", 1.5);
  await sel.selectOption("2024");
  demo.acao("Escolhe 2024 no ano de referência.");
  await expect(cab).toContainText("O dinheiro também é de 2024");
  await demo.destacar(cab, "Agora o cabeçalho diz que o dinheiro também é de 2024: os repasses, a execução fechada e o PDDE.", 3);
  await expect(din.getByRole("table", { name: /^Repasses de 2024/ })).toBeVisible();
  await demo.destacar(din.getByRole("table", { name: /^Repasses de 2024/ }), "Os repasses passam a ser os de 2024.", 2);
  await expect(din.getByText(/exercício 2024, fechado/)).toBeVisible();
  await demo.destacar(din.getByText(/exercício 2024, fechado/), "A execução orçamentária é a do exercício de 2024.", 2);
  await expect(fnde).toContainText("exercício 2024");
  await demo.destacar(fnde, "E o PDDE, no exercício de 2024, com a pendência que a escola tinha naquele ano.", 2.5);

  // Cena 4 — A página pública (#1071): o conselheiro confere.
  await demo.cena("A página pública do município", "O conselheiro confere o documento");
  await demo.ir("/municipio/dinheiro?codigo_ibge=9997401", "O conselheiro confere o documento na página pública do dinheiro do município, aberta a qualquer pessoa.");
  const repPub = page.getByRole("table", { name: "Repasses federais por programa e ano" });
  await expect(repPub.getByTestId("repasse-ate")).toHaveText(`até ${mes}`);
  await demo.destacar(repPub.getByRole("columnheader", { name: new RegExp(String(anoAtual)) }),
    `A coluna de ${anoAtual} também diz até ${mes}: não se lê como um ano inteiro ao lado de 2024 e 2025.`, 3);
  // #1075: o PDDE por rede, logo abaixo, com o mesmo mês
  const pddePub = page.getByRole("table", { name: "PDDE por rede e ano" });
  await expect(pddePub.getByTestId("pdde-ate")).toHaveText(`até ${mes}`);
  await demo.destacar(pddePub.getByRole("rowheader", { name: new RegExp(String(anoAtual)) }),
    `E o PDDE das escolas, por rede: ${anoAtual} também vai até ${mes}.`, 2.5);
  demo.nota("O documento imprime ou vira PDF pelo botão do alto; o ano vai na URL (?ano=2024).");
  await demo.pausa(1);
});
