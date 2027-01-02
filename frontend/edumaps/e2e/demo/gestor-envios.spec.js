// e2e/demo/gestor-envios.spec.js
//
// Demo (#1181, rodada EV): a diretora abre o aviso da semana passada e lê, numa
// frase, a quantas famílias chegou e quantas falharam, e vê quem falhou.
// Depois compõe um aviso novo para a mesma lista e confere a prévia: quantas
// pessoas vão receber e como o e-mail chega. O vídeo não dispara o envio.
// Dados fictícios do seed (backend/script/e2e_demo.pl, demo gestor-envios).
import { test, expect } from "./lib/demo.js";

test("gestor-envios @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "Envios às listas: mandar o aviso e saber a quem chegou",
    descricao:
      "A diretora lê, numa frase, a quantas famílias o aviso chegou e quantas falharam, e vê quem falhou. Depois escreve um aviso novo para a lista das famílias e confere, na prévia, quantas pessoas vão receber e como o e-mail chega.",
    funcionalidade: "Envios para listas (e-mail e Telegram)",
    publicos: ["gestor"],
  });

  // Cena 1 — Os envios.
  await demo.cena("Os envios da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/envios", "A diretora abre os envios às listas.");
  await demo.destacar(page.getByTestId("envios-subtitulo"), "Por e-mail, pelo Telegram ou pelo WhatsApp da rede, para quem se inscreveu nas listas da escola.", 3.5);
  const linha = page.getByTestId("envio-row").filter({ hasText: "Reunião de pais na sexta" });
  await demo.destacar(linha, "O aviso da reunião de pais, da semana passada.", 2.5);
  await demo.clicar(linha.getByRole("button", { name: /Ver envio/ }), "Ela abre o aviso.");

  // Cena 2 — Chegou a quem.
  await demo.cena("Chegou a quem?", "A resposta numa frase");
  const frase = page.getByTestId("envio-frase");
  await expect(frase).toContainText("Saiu para 21 das 24 pessoas");
  await demo.destacar(frase, "Saiu para vinte e uma das vinte e quatro famílias. Duas falharam, e uma tinha saído da lista antes.", 5);
  await demo.clicar(page.getByTestId("envio-ver-falhas"), "Ela quer saber quem falhou.");
  await expect(page.getByTestId("destinatario-row")).toHaveCount(2);
  await demo.destacar(page.getByTestId("destinatarios-tabela"), "As duas famílias com o e-mail errado: dá para pedir o certo na próxima reunião.", 4);

  // Cena 3 — Um aviso novo.
  await demo.cena("Um aviso novo", "Até a prévia");
  await demo.clicar(page.getByRole("button", { name: "← Voltar aos envios" }).first(), "Ela volta aos envios.");
  await demo.clicar(page.getByRole("button", { name: "+ Novo envio" }), "E cria um aviso novo.");
  await page.getByLabel("Enviar para").selectOption({ label: "Famílias do 5º ano" });
  await page.getByLabel("Motivo", { exact: true }).selectOption("lembrete");
  await page.getByLabel("Assunto").fill("Lembrete: festa da primavera no sábado");
  await page.getByRole("textbox", { name: "Mensagem", exact: true }).fill("A festa da primavera é no sábado, das 9h às 13h, no pátio.\n\nTraga um prato para dividir.");
  demo.acao("Escolhe a lista, o motivo, e escreve o assunto e a mensagem.");
  await demo.destacar(page.getByTestId("corpo-previa"), "Ao lado, como a mensagem fica.", 2.5);
  await demo.clicar(page.getByRole("button", { name: "Pré-visualizar" }), "Pede a prévia.");
  const est = page.getByTestId("previa-estimativa");
  await expect(est).toContainText("pessoas");
  await demo.destacar(est, "Antes de enviar, quantas pessoas vão receber, sem contar quem saiu da lista.", 3.5);
  await demo.destacar(page.getByTestId("previa-final"), "E o e-mail como chega, com o rodapé que diz por que a pessoa recebe e como sair da lista.", 4);
  await demo.pausa(1);
});
