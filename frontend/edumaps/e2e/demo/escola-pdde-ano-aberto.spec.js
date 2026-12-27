// e2e/demo/escola-pdde-ano-aberto.spec.js
//
// Demo (#1077, GP-01): o PDDE da escola no ano que ainda não acabou. A 2ª
// parcela ainda não chegou à base: o ano diz até que mês ela vai, os meses
// depois dele não aparecem como "sem repasse", e a comparação entre os anos e
// o valor por aluno usam só os anos completos. Dados fictícios do seed
// (Escola Municipal Ipê Amarelo, UF "ZZ").
import { test, expect } from "./lib/demo.js";

test("escola-pdde-ano-aberto @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "O PDDE da escola no ano que ainda não acabou",
    descricao:
      "A diretora abre o dinheiro da escola: o ano corrente diz até que mês a base vai, os meses ainda não carregados não aparecem como sem repasse, e a comparação entre os anos e o valor por aluno usam só os anos completos.",
    funcionalidade: "O dinheiro da escola: os repasses do PDDE",
    publicos: ["gestor"],
  });
  const anoAtual = new Date().getFullYear();
  const mes = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"][Math.max(0, new Date().getMonth() - 1)];

  // Cena 1 — Os repasses por ano.
  await demo.cena("O PDDE da escola", "Escola Municipal Ipê Amarelo (dados fictícios)");
  await demo.ir("/gestor/dinheiro", "A diretora abre o dinheiro da escola: os repasses do PDDE, ano a ano.");
  const ate = page.getByTestId("pdde-escola-ate");
  await expect(ate).toContainText(`até ${mes}`);
  await demo.destacar(ate, `O ano de ${anoAtual} ainda não acabou na base: ela vai até ${mes}. A segunda parcela ainda não chegou.`, 3);

  // Cena 2 — A comparação usa os anos completos.
  await demo.cena("Os anos completos", "A comparação não pune o ano aberto");
  const frase = page.getByText(/recebeu|parecido nos anos carregados/).first();
  await expect(frase).not.toContainText(String(anoAtual));
  await demo.destacar(frase, "A comparação entre os anos usa só 2024 e 2025: o ano aberto não aparece como se a escola tivesse recebido menos.", 3);

  // Cena 3 — A tabela e o por aluno.
  await demo.cena("Mês a mês", "O que ainda não foi carregado");
  await demo.clicar(page.getByText("Ver os valores em tabela"), "Na tabela, mês a mês:");
  const naoCarregado = page.getByTestId("mes-nao-carregado").first();
  await expect(naoCarregado).toBeVisible();
  await demo.destacar(page.getByRole("row", { name: new RegExp(`^${anoAtual}`) }),
    `Os meses depois de ${mes} têm um ponto: ainda não carregados, não "sem repasse".`, 3);
  const porAluno = page.getByRole("heading", { name: /Por aluno, em/ });
  await expect(porAluno).not.toContainText(String(anoAtual));
  await demo.destacar(porAluno, "E o valor por aluno usa o último ano completo, 2025. Esta escola fictícia não tem matrícula no Censo, então o valor fica em branco.", 3);
  demo.nota("O mês da base vem da data da carga do PDDE: o PDDE não é pago todo mês, então o último mês com repasse da escola não diz até onde a base vai.");
  await demo.pausa(1);
});
