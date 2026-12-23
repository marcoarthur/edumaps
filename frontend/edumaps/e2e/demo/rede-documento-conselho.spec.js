// e2e/demo/rede-documento-conselho.spec.js
//
// Demo (#1060, com #1050 e #1056): a secretaria monta o documento da rede
// para o conselho. O ano de referência vale para o Mural, os pedidos e a
// autoavaliação, e o dinheiro da educação o segue quando há dado dele; sem
// dado, cada bloco mostra o último ano, e o cabeçalho diz qual. Dados
// fictícios do seed (Vila Esperança, UF "ZZ").
import { test, expect } from "./lib/demo.js";

test("rede-documento-conselho @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Documento para o conselho: o ano de referência e o dinheiro da educação",
    descricao:
      "A secretaria monta o documento da rede para o conselho: escolhe o ano de referência, e o dinheiro da educação (repasses, execução e PDDE) segue esse ano quando já há dado dele. Quando ainda não há, o documento mostra o último ano com dado e diz isso no cabeçalho.",
    funcionalidade: "Documento da rede para o conselho",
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

  // Cena 2 — Sem dado do ano, o último ano.
  await demo.cena(`O dinheiro de ${anoAtual}`, "Ainda sem dado: o último ano");
  await expect(cab).toContainText(`de ${anoAtual} quando já há dado; senão, do último ano com dado`);
  await demo.destacar(cab, `O dinheiro de ${anoAtual} ainda não chegou. O cabeçalho avisa: cada bloco mostra o último ano com dado, 2025.`, 3);
  await expect(din.getByRole("table", { name: /^Repasses de 2025/ })).toBeVisible();
  await demo.destacar(din.getByRole("table", { name: /^Repasses de 2025/ }), "Os repasses federais de 2025, por programa.", 2);
  await expect(fnde).toContainText("exercício 2025");
  await demo.destacar(fnde, "E a situação das escolas no FNDE, no exercício de 2025.", 1.5);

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
  demo.nota("O documento imprime ou vira PDF pelo botão do alto; o ano vai na URL (?ano=2024).");
  await demo.pausa(1);
});
