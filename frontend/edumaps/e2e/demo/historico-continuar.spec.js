// e2e/demo/historico-continuar.spec.js
//
// Demo (#1128 e #1129, rodada HC): a diretora procura no histórico, sem
// acento, a conversa que salvou com o Assistente, e a abre para continuar. As
// conversas são fictícias (seed), sem chamar o modelo.
import { test, expect } from "./lib/demo.js";

test("historico-continuar @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "Continuar uma conversa salva com o Assistente",
    descricao:
      "A diretora procura no histórico, sem acento, a conversa que salvou com o Assistente do Censo, e acha também pelo título. A conversa abre no Assistente para continuar: as perguntas novas entram no fim e são gravadas nela.",
    funcionalidade: "Histórico de conversas",
    publicos: ["gestor"],
  });

  await demo.cena("O histórico de conversas", "Diretora Helena (demonstração)");
  await demo.ir("/chat/historico", "A diretora abre as conversas que salvou com o Assistente.");
  const busca = page.getByRole("searchbox").or(page.getByPlaceholder(/Buscar/i)).first();
  await demo.digitar(busca, "matriculas", "Ela procura matriculas, sem acento, como escreve no celular.");
  const trecho = page.getByTestId("conversa-trecho").first();
  await expect(trecho).toContainText(/matrículas/i);
  await demo.destacar(trecho, "A busca acha a conversa e destaca a palavra como foi escrita, com o acento.", 3.5);

  await demo.digitar(busca, "reuniao de pais", "Ela lembra do título que deu: reunião de pais.");
  await expect(page.getByTestId("conversa-trecho").first()).toContainText("Reunião de pais");
  demo.nota("O título também entra na busca.");
  await demo.pausa(2);

  await demo.cena("Continuar a conversa", "No Assistente do Censo");
  await demo.clicar(page.getByTestId("conversa-continuar").first(), "Ela abre a conversa no Assistente.");
  await expect(page).toHaveURL(/\/chat\/censo\?conversa=\d+/);
  const aviso = page.getByTestId("chat-continuando");
  await expect(aviso).toContainText("Reunião de pais");
  await demo.destacar(aviso,
    "A conversa abre no Assistente. As perguntas novas entram no fim e são gravadas nela, sem criar outra. O Assistente responde a cada pergunta sozinha.", 5);
  await demo.destacar(page.getByTestId("chat-salvar-na-conversa"), "O botão grava só as mensagens novas na mesma conversa.", 3);
  await demo.pausa(1);
});
