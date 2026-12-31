// e2e/demo/pesquisa-resposta.spec.js
//
// Demo (#1163, rodada DR): a mãe de um aluno abre o link da pesquisa da escola,
// responde sem cadastro, e a diretora vê a resposta somada nos resultados.
// Dados fictícios do seed (backend/script/e2e_demo.pl, demo pesquisa-resposta).
import { test, expect } from "./lib/demo.js";

test("pesquisa-resposta @demo", async ({ demo, page }) => {
  const { escola, pesquisa_id, pesquisa_token } = demo.seed;
  demo.meta({
    titulo: "A pesquisa da escola: a família responde pelo link",
    descricao:
      "A mãe de um aluno abre o link da pesquisa da escola no celular e responde sem cadastro: a pergunta de uma opção, a de várias e a sugestão. A diretora vê a resposta somada aos resultados, por pergunta.",
    funcionalidade: "Resposta de pesquisa",
    publicos: ["comunidade", "gestor"],
  });

  // Cena 1 — O link.
  await demo.cena("O link da pesquisa", `${escola} (dados fictícios)`);
  await demo.ir(`/p/${pesquisa_token}`, "A mãe abre o link que a escola mandou no grupo da turma.");
  await expect(page.getByRole("heading", { name: "O que a escola deve priorizar em 2026?" })).toBeVisible();
  const p1 = page.getByRole("region", { name: "Pergunta 1" });
  await demo.destacar(p1, "Não precisa de cadastro: as perguntas vêm uma embaixo da outra.", 3);

  // Cena 2 — As respostas.
  await demo.cena("A resposta", "Uma opção, várias e a sugestão");
  await p1.getByLabel("Sim").check();
  demo.acao("O horário de entrada está bom: sim.");
  const p2 = page.getByRole("region", { name: "Pergunta 2" });
  await p2.getByLabel("A biblioteca").check();
  await p2.getByLabel("A comunicação com as famílias").check();
  demo.acao("Melhorar primeiro: a biblioteca e a comunicação com as famílias.");
  await page.getByRole("region", { name: "Pergunta 3" }).locator("textarea").fill("Um aviso no grupo quando a biblioteca abrir no sábado.");
  demo.acao("E a sugestão.");
  await demo.destacar(p2, "Na pergunta de várias opções, ela marca mais de uma.", 2.5);
  await demo.clicar(page.getByRole("button", { name: "Enviar resposta" }), "Ela envia a resposta.");
  await expect(page.getByRole("heading", { name: "Obrigado por responder!" })).toBeVisible();
  await demo.destacar(page.getByRole("heading", { name: "Obrigado por responder!" }), "Pronto: a resposta chegou à escola.", 2.5);

  // Cena 3 — Os resultados.
  await demo.cena("Os resultados", "A diretora vê a resposta somada");
  await demo.ir(`/gestor/pesquisas/resultados?pesquisa=${pesquisa_id}`, "Na conta da escola, a diretora abre os resultados.");
  const total = page.locator('[data-tour="pesq-resultados-total"]');
  await expect(total).toContainText("10");
  await demo.destacar(total, "Eram nove respostas; com a da mãe, dez.", 3);
  const r2 = page.getByRole("region", { name: "Resultado pergunta 2" });
  await expect(r2).toContainText("9 (100%)");
  await expect(r2).toContainText("9 respostas");
  await demo.destacar(r2, "Nove famílias responderam a esta pergunta, e todas marcaram a biblioteca. Como cada uma pode marcar mais de uma opção, a soma passa de cem por cento.", 5);
  await demo.pausa(1);
});
