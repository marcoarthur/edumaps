// e2e/demo/gestor-pesquisas.spec.js
//
// Demo (#1171, rodada PQ): a diretora vê na lista quantas famílias
// responderam, lê no resultado de quando a quando, e encerra a pesquisa. O
// link passa a dizer que ela foi encerrada.
// Dados fictícios do seed (backend/script/e2e_demo.pl, demo gestor-pesquisas).
import { test, expect } from "./lib/demo.js";

test("gestor-pesquisas @demo", async ({ demo, page }) => {
  const { escola, pesquisa_id: id, pesquisa_token: token } = demo.seed;
  demo.meta({
    titulo: "Pesquisas com a comunidade: quantos responderam e como encerrar",
    descricao:
      "A diretora vê na lista quantas pessoas responderam a cada pesquisa, lê no resultado o período das respostas e encerra a pesquisa. O link deixa de aceitar respostas e diz quando a pesquisa foi encerrada; o resultado fica.",
    funcionalidade: "Pesquisas com a comunidade",
    publicos: ["gestor", "comunidade"],
  });
  const linha = page.locator("li").filter({ hasText: "O que a escola deve priorizar em 2026?" });

  // Cena 1 — A lista.
  await demo.cena("Quantos responderam", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/pesquisas", "A diretora abre as pesquisas da escola.");
  await expect(linha.getByTestId("pesq-n-respostas")).toHaveText(/9\s+respostas/);
  await demo.destacar(linha.getByTestId("pesq-n-respostas"), "A lista já diz quantas pessoas responderam: 9, sem abrir o resultado.", 3);

  // Cena 2 — O resultado.
  await demo.cena("De quando a quando", "O período que a ata do conselho pede");
  await demo.clicar(linha.getByRole("link", { name: "Resultados" }), "Abre o resultado.");
  await expect(page.getByTestId("pesq-periodo")).toBeVisible();
  await demo.destacar(page.getByTestId("pesq-estado"), "A pesquisa ainda recebe respostas.", 2);
  await demo.destacar(page.getByTestId("pesq-periodo"), "E o resultado diz o período: da primeira à última resposta.", 3);

  // Cena 3 — Encerrar.
  await demo.cena("Encerrar a pesquisa", "Para não somar respostas de outro momento");
  await demo.ir("/gestor/pesquisas", "Volta à lista.");
  await demo.clicar(linha.getByRole("button", { name: "Encerrar" }), 'Clica em "Encerrar".');
  await demo.destacar(linha.getByTestId("pesq-encerrar-confirma"), "A confirmação fica na própria linha: encerrar é definitivo, e o link para de aceitar respostas.", 3);
  await demo.clicar(linha.getByRole("button", { name: "Encerrar" }), "Confirma.");
  await expect(linha.getByText("Encerrada", { exact: true })).toBeVisible();
  await demo.destacar(linha, "A pesquisa aparece como encerrada, com a data. O resultado continua lá.", 3);
  demo.nota("Para perguntar de novo, a diretora cria outra pesquisa: reabrir misturaria dois momentos.");

  // Cena 4 — O link.
  await demo.cena("O link encerrado", "Quem recebeu o link entende por que não responde");
  await demo.ir(`/p/${token}`, "Uma família abre o link que recebeu no grupo da turma.");
  await expect(page.getByTestId("pesquisa-encerrada")).toBeVisible();
  await expect(page.getByRole("button", { name: "Enviar resposta" })).toHaveCount(0);
  await demo.destacar(page.getByTestId("pesquisa-encerrada"), "O link não some: diz que a pesquisa foi encerrada, e quando.", 3);

  // Cena 5 — O resultado fica.
  await demo.cena("O resultado fica", "Com a data do encerramento");
  await demo.ir(`/gestor/pesquisas/resultados?pesquisa=${id}`, "De volta ao resultado.");
  await expect(page.getByTestId("pesq-estado")).toContainText("Encerrada em");
  await demo.destacar(page.getByTestId("pesq-estado"), "O resultado fica, com a data do encerramento: as 9 respostas não mudam mais.", 3);
  await demo.pausa(1);
});
