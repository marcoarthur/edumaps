// e2e/demo/gestao-censo.spec.js
//
// Demo (#992, rodada PD): a diretora lê o que o Censo registrou sobre a
// gestão da escola, ao lado da rede no município e na UF. Descritivo, sem
// nota. Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("gestao-censo @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "Painel do gestor: a gestão da escola no Censo, ao lado da rede",
    descricao:
      "A diretora vê o que o Censo Escolar registrou sobre os gestores da escola (a formação em gestão de 80 horas ou mais, a pós-graduação e a via de acesso ao cargo) ao lado da rede do município e da UF. Só ela vê a escola; a secretaria vê só o número da rede. Não é nota.",
    funcionalidade: "Painel do gestor: a gestão da escola no Censo",
    publicos: ["gestor", "secretaria"],
  });

  // Cena 1 — O cartão.
  await demo.cena("A gestão da escola no Censo", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  // #1010: a seção começa recolhida; o resumo diz o que há dentro
  const secao = page.getByTestId("secao-gestao");
  await secao.scrollIntoViewIfNeeded();
  await demo.clicar(secao.getByRole("button", { name: "A gestão da escola no Censo" }), "Ela abre a seção da gestão da escola no Censo.");
  const cartao = page.getByTestId("gestao-censo");
  await expect(cartao).toBeVisible();
  await demo.destacar(secao.getByRole("heading", { level: 2 }), "A seção mostra o que o Censo Escolar registrou sobre a gestão da escola.", 2.5);
  await demo.destacar(page.getByTestId("gestao-censo-aviso"),
    "O dado é de maio, pode ser de quem dirigia a escola antes, e não é nota nem avaliação.", 3.5);

  // Cena 2 — A formação, ao lado da rede.
  await demo.cena("A formação, ao lado da rede", "Onde estou em relação às outras escolas");
  const itens = page.getByTestId("gestao-censo-itens");
  const gestao = itens.getByTestId("gestao-censo-linha").first();
  await expect(gestao).toContainText("0 de 1");
  await demo.destacar(gestao, "A formação em gestão escolar de 80 horas ou mais: a escola não tem; a rede do município e a da UF, em parte.", 4);
  await demo.destacar(itens.getByTestId("gestao-censo-linha").nth(2), "A pós-graduação: a escola tem.", 2);
  demo.nota("Destacar que a comparação é só informativa: a proporção da rede, sem ranking.");

  // Cena 3 — A via de acesso, sem julgamento.
  await demo.cena("Como os gestores chegaram ao cargo", "Sem julgamento");
  const acesso = page.getByTestId("gestao-censo-acesso");
  await expect(acesso).toContainText("Indicação ou escolha da gestão");
  await demo.destacar(acesso, "A via de acesso, como o Censo pergunta, ao lado da rede. Nenhuma é melhor que outra nesta leitura.", 3.5);
  await demo.destacar(cartao.getByText(/a secretaria vê só o número da rede/), "Só a diretora vê a escola. A secretaria vê só o número da rede.", 3);
  await demo.pausa(1);
});
