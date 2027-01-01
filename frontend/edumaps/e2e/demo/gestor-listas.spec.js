// e2e/demo/gestor-listas.spec.js
//
// Demo (#1175, rodada LQ): a diretora cria a lista da reunião de pais, gera o
// QR com prazo, abre o cartaz para imprimir, uma mãe se inscreve pelo link e
// a inscrição aparece na lista.
// Dados fictícios do seed (backend/script/e2e_demo.pl, demo gestor-listas).
import { test, expect } from "./lib/demo.js";

test("gestor-listas @demo", async ({ demo, page }) => {
  const { escola } = demo.seed;
  demo.meta({
    titulo: "Listas com QR: do QR ao cartaz na parede da escola",
    descricao:
      "A diretora cria a lista da reunião de pais, gera o QR com prazo e abre o cartaz para imprimir, com o nome da escola, o link, a validade e o aviso de privacidade. Uma mãe se inscreve pelo celular, sem conta, e a inscrição aparece na lista.",
    funcionalidade: "Listas com autoinscrição por QR",
    publicos: ["gestor", "comunidade", "terceiro setor"],
  });
  const NOME = "Reunião de pais do 6º ano";
  const linha = page.getByTestId("lista-row").filter({ hasText: NOME });
  const prazo = new Date(Date.now() + 30 * 864e5);
  const pad = (n) => String(n).padStart(2, "0");
  const prazoInput = `${prazo.getFullYear()}-${pad(prazo.getMonth() + 1)}-${pad(prazo.getDate())}T18:00`;

  // Cena 1 — A lista.
  await demo.cena("A lista da reunião de pais", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/listas", "A diretora abre as listas da escola.");
  await demo.clicar(page.getByRole("button", { name: "+ Nova lista" }), 'Clica em "Nova lista".');
  await page.getByPlaceholder(/Nome da lista/).fill(NOME);
  await page.getByPlaceholder("Descrição (opcional)").fill("Avisos e lembretes da reunião de março");
  demo.acao("Dá o nome e diz para que serve. A lista coleta o telefone.");
  await demo.clicar(page.getByRole("button", { name: "Criar lista" }), "Cria a lista.");
  await expect(linha).toBeVisible();

  // Cena 2 — O QR com prazo.
  await demo.cena("O QR, com prazo", "Até o dia da reunião");
  await demo.clicar(linha.getByRole("button", { name: `QR code de ${NOME}` }), 'Clica em "Gerar QR".');
  await page.getByLabel("Válido até (opcional)").fill(prazoInput);
  await page.getByLabel("Limite de inscrições (opcional)").fill("60");
  demo.acao("Põe o prazo, o dia da reunião, e o limite de 60 inscrições.");
  await demo.clicar(page.getByRole("button", { name: "Gerar QR code" }), "Gera o QR.");
  await expect(page.getByTestId("qr-cartaz")).toBeVisible();
  const link = await page.getByTestId("qr-link").inputValue();
  const caminho = new URL(link, page.url()).pathname;

  // Cena 3 — O cartaz.
  await demo.cena("O cartaz para imprimir", "A escola, a lista, o QR, o prazo e a privacidade");
  await demo.clicar(page.getByTestId("qr-cartaz"), 'Clica em "Imprimir cartaz".');
  const cartaz = page.getByTestId("cartaz");
  await expect(cartaz).toBeVisible();
  await expect(cartaz).toContainText(NOME);
  await demo.destacar(cartaz, "O cartaz traz o nome da escola e da lista, o QR e o link, para quem não usa a câmera.", 3.5);
  await demo.destacar(page.getByTestId("cartaz-validade"), "E o prazo: as famílias sabem até quando podem se inscrever.", 2.5);
  await demo.destacar(page.getByTestId("cartaz-privacidade"), "No pé, o aviso: os dados ficam só com a escola, e a pessoa sai quando quiser.", 3);
  demo.nota('O botão "Imprimir cartaz" abre a impressão do navegador, que também salva em PDF. O vídeo não imprime.');

  // Cena 4 — A inscrição.
  await demo.cena("Uma mãe se inscreve", "Pelo celular, sem conta");
  await demo.ir(caminho, "Uma mãe aponta a câmera para o cartaz e abre o link.");
  await page.getByPlaceholder("Seu nome completo").fill("Luiza Pereira (fictícia)");
  await page.getByPlaceholder("(00) 00000-0000").fill("(99) 99999-0001");
  demo.acao("Deixa o nome e o telefone.");
  await page.getByRole("checkbox").check();
  demo.acao("Autoriza a escola a guardar o contato.");
  await demo.clicar(page.getByRole("button", { name: "Inscrever-me" }), "Inscreve-se.");
  await expect(page.getByTestId("inscricao-sucesso")).toBeVisible();
  await demo.destacar(page.getByTestId("inscricao-sucesso"), "Pronto. A página dá o link para ela remover os próprios dados quando quiser.", 3);

  // Cena 5 — Na lista.
  await demo.cena("A inscrição na lista", "E até quando o QR vale");
  await demo.ir("/gestor/listas", "De volta às listas da escola.");
  await expect(linha.getByTestId("lista-qr-ativo")).toContainText("1 de 60 inscrições");
  await demo.destacar(linha, "A linha diz quantos se inscreveram, até quando o QR vale e quantas vagas sobram, sem abrir nada.", 3.5);
  await demo.clicar(linha.getByRole("button", { name: `Ver inscrições de ${NOME}` }), "Abre as inscrições.");
  await expect(page.getByTestId("membros-table")).toContainText("Luiza Pereira");
  await demo.destacar(page.getByTestId("membros-table"), "A mãe está na lista. Só a escola vê os contatos.", 3);
  await demo.pausa(1);
});
