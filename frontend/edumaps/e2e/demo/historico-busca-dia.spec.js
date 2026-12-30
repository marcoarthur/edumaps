// e2e/demo/historico-busca-dia.spec.js
//
// Demo (#1147, rodada HD): a diretora procura no histórico do Assistente uma
// conversa de um dia certo. A busca diz quantas casam, traz as seguintes com
// "Mostrar mais" e vale dentro do dia escolhido no calendário. Conversas
// fictícias (seed), sem chamar o modelo.
import { test, expect } from "./lib/demo.js";

test("historico-busca-dia @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "O histórico do Assistente: a busca no dia e além das 20",
    descricao:
      "A diretora procura uma conversa salva com o Assistente. A busca diz quantas conversas casam, traz as seguintes com Mostrar mais e vale dentro do dia escolhido no calendário, sem um apagar o outro.",
    funcionalidade: "Histórico de conversas: a busca no dia",
    publicos: ["gestor", "pesquisa"],
  });

  await demo.cena("Muitas conversas sobre o mesmo assunto", "Diretora Helena (demonstração)");
  await demo.ir("/chat/historico", "A diretora abre as conversas que salvou com o Assistente.");
  const busca = page.getByPlaceholder(/Buscar/i);
  await demo.digitar(busca, "matricula", "Ela procura matricula.");
  const total = page.getByTestId("historico-busca-total");
  await expect(total).toContainText("22 conversas casam com a busca; mostrando 20");
  await demo.destacar(total, "São 22 conversas sobre matrícula; a tela diz isso e mostra as 20 mais recentes.", 3.5);
  await demo.clicar(page.getByTestId("historico-mostrar-mais"), "Ela pede as seguintes.");
  await expect(total).toContainText("22 conversas casam com a busca.");
  await demo.destacar(total, "As duas que faltavam entram no fim da lista.", 2.5);

  await demo.cena("A conversa do dia 10", "O dia e a busca juntos");
  await demo.clicar(page.getByRole("button", { name: "10 - 2 conversa(s)" }), "Ela lembra que foi no dia 10 e escolhe o dia no calendário.");
  const faixa = page.getByTestId("historico-filtro-dia");
  await expect(faixa).toContainText("casam com a busca");
  await expect(busca).toHaveValue("matricula");
  await expect(total).toContainText("2 conversas casam com a busca.");
  await demo.destacar(faixa, "A busca continua e passa a valer só no dia 10: duas conversas. Antes, escolher o dia apagava a busca.", 4);
  await demo.clicar(page.getByRole("button", { name: "Ver todas" }), "Ver todas tira só o dia.");
  await expect(total).toContainText("22 conversas casam");
  await demo.pausa(1.5);
});
