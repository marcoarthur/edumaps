// e2e/demo/mural-identidade.spec.js
//
// Demo (#980): a diretora põe a foto da escola e os links das redes sociais no
// Mural. Na página pública, a foto, os links e o pedido de retirada: a foto
// sai do ar na hora; a diretora lê o motivo e repõe. A foto é um desenho
// fictício da fachada, gerado no próprio navegador (sem pessoas).
import { test, expect } from "./lib/demo.js";

// A fachada fictícia: céu, prédio, janelas, porta e a placa. Nenhuma pessoa.
function desenharFachada() {
  const c = document.createElement("canvas");
  c.width = 1920;
  c.height = 1080;
  const g = c.getContext("2d");
  const ceu = g.createLinearGradient(0, 0, 0, 700);
  ceu.addColorStop(0, "#7cc4f0");
  ceu.addColorStop(1, "#d8efff");
  g.fillStyle = ceu;
  g.fillRect(0, 0, 1920, 1080);
  g.fillStyle = "#6cbf5a";
  g.fillRect(0, 860, 1920, 220);
  g.fillStyle = "#f3d27a";
  g.fillRect(260, 330, 1400, 560);
  g.fillStyle = "#c8553d";
  g.beginPath();
  g.moveTo(220, 340);
  g.lineTo(960, 120);
  g.lineTo(1700, 340);
  g.fill();
  g.fillStyle = "#3d7ab8";
  for (let i = 0; i < 6; i++) for (let j = 0; j < 2; j++) g.fillRect(340 + i * 220, 430 + j * 190, 140, 110);
  g.fillStyle = "#2f5aa8";
  g.fillRect(890, 700, 140, 190);
  g.fillStyle = "#ffffff";
  g.fillRect(700, 250, 520, 70);
  g.fillStyle = "#1f2937";
  g.font = "bold 44px sans-serif";
  g.textAlign = "center";
  g.fillText("ESCOLA IPÊ AMARELO", 960, 300);
  g.fillStyle = "#e0b100";
  for (const x of [150, 1770]) {
    g.fillRect(x - 12, 720, 24, 160);
    g.beginPath();
    g.arc(x, 690, 90, 0, Math.PI * 2);
    g.fill();
  }
  return c.toDataURL("image/jpeg", 0.92).split(",")[1];
}

test("mural-identidade @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "Mural Público: a foto da escola e as redes sociais",
    descricao:
      "A diretora põe a foto da fachada no alto do Mural e os links das redes sociais da escola. A foto não pode mostrar pessoas identificáveis. Qualquer pessoa pode pedir a retirada de uma imagem, que sai do ar na hora até a escola revisar.",
    funcionalidade: "Mural Público da Escola: a foto e as redes sociais",
    publicos: ["gestor", "família", "secretaria"],
  });

  // Cena 1 — A regra.
  await demo.cena("A foto da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/mural", "A diretora abre o Mural da escola, pelo painel do gestor.");
  const cartao = page.getByTestId("mural-identidade");
  await demo.destacar(page.getByTestId("mural-capa-regra"), "A regra: a foto não mostra pessoas identificáveis, nem nomes ou símbolos de gestão. Foto com alunos fica nas redes da escola.", 3);
  demo.nota("Pausa longa na regra: é o que protege as crianças e evita a promoção pessoal.");

  // Cena 2 — Enviar a foto.
  await demo.cena("Enviar a foto", "O navegador reduz a foto e tira a localização");
  const b64 = await page.evaluate(desenharFachada);
  const arquivo = page.getByTestId("mural-capa-arquivo");
  await demo.destacar(page.getByTestId("mural-capa-escolher"), "Ela escolhe a foto da fachada, tirada com o celular.", 1);
  await arquivo.setInputFiles({ name: "fachada.jpg", mimeType: "image/jpeg", buffer: Buffer.from(b64, "base64") });
  const reduzida = cartao.getByText(/Reduzida para/);
  await expect(reduzida).toBeVisible();
  await demo.destacar(reduzida, "A foto é reduzida no próprio navegador, sem a localização do celular.", 2);
  await demo.digitar(page.getByTestId("mural-capa-alt"), "Fachada amarela da escola, com o telhado vermelho e os ipês.", "Ela descreve a foto para quem não a vê.");
  await demo.clicar(page.getByTestId("mural-capa-declaracao"), "Marca a declaração: sem pessoas identificáveis e sem promoção pessoal.");
  await demo.clicar(page.getByTestId("mural-capa-publicar"), "Publica a foto no Mural.");
  await expect(page.getByTestId("mural-capa-no-ar")).toBeVisible();
  await demo.destacar(page.getByTestId("mural-capa"), "A foto está no ar.", 1.5);

  // Cena 3 — Os links.
  await demo.cena("As redes sociais", "Só o link, nunca o feed");
  await demo.digitar(page.getByTestId("mural-link-instagram"), "https://www.instagram.com/escolaipeamarelo", "O perfil da escola no Instagram.");
  await demo.digitar(page.getByTestId("mural-link-site"), "https://ipeamarelo.vilaesperanca.edu.br", "E o site oficial da escola.");
  await demo.clicar(page.getByTestId("mural-links-salvar"), "Salva os links.");
  await expect(page.getByTestId("mural-link-instagram")).toHaveValue("https://www.instagram.com/escolaipeamarelo");

  // Cena 4 — A página pública.
  await demo.cena("A página pública", "Como a família vê");
  await demo.ir(`/mural/${inep}`, "Na página pública do Mural, a foto aparece no alto.");
  const capa = page.locator("figure.capa img");
  await expect(capa).toBeVisible();
  await demo.destacar(capa, "A foto da escola. É ela que aparece quando alguém compartilha o link no WhatsApp.", 2.5);
  await demo.destacar(page.locator("nav.redes"), "Os links das redes, com o aviso de que os perfis são mantidos pela escola.", 2.5);

  // Cena 5 — O pedido de retirada.
  await demo.cena("Pedir a retirada de uma imagem", "Qualquer pessoa, sem login");
  await demo.clicar(page.locator("figure.capa summary"), "Qualquer pessoa pode pedir a retirada da imagem.");
  await demo.digitar(page.locator("figure.capa textarea"), "Quero confirmar se a foto não mostra nenhuma criança.", "Escreve o motivo.");
  await demo.clicar(page.locator("figure.capa button[type=submit]"), "Envia o pedido.");
  await expect(page.locator("p.msg")).toContainText("saiu do ar");
  await expect(page.locator("figure.capa")).toHaveCount(0);
  await demo.destacar(page.locator("p.msg"), "A foto sai do ar na hora, até a escola revisar.", 2.5);
  demo.nota("Destacar: a retirada é imediata; ninguém precisa esperar a escola responder.");

  // Cena 6 — A escola revisa.
  await demo.cena("A escola revisa", "O motivo e a decisão");
  await demo.ir(`/gestor/painel?inep=${inep}`, "De volta ao painel, a diretora vê o pedido no alto.");
  // #1010: a frase-resposta avisa e leva ao Mural da escola
  const foraDoAr = page.getByTestId("resposta-item").filter({ hasText: "fora do ar" });
  await demo.destacar(foraDoAr, "A foto do Mural está fora do ar por um pedido de retirada.", 2);
  await demo.clicar(foraDoAr.getByRole("link", { name: "Revisar" }), "Ela clica em Revisar.");
  const retirada = page.getByTestId("mural-capa-retirada");
  await expect(retirada).toContainText("Quero confirmar se a foto não mostra nenhuma criança.");
  await demo.destacar(retirada, "Ela lê o motivo. A foto é só a fachada, sem pessoas.", 2.5);
  await demo.clicar(retirada.getByRole("button", { name: "Repor a foto" }), "Então ela repõe a foto.");
  await expect(page.getByTestId("mural-capa-no-ar")).toBeVisible();
  await demo.destacar(page.getByTestId("mural-capa"), "A foto volta ao ar. Se mostrasse uma criança, ela apagaria.", 2);

  // Cena 7 — A revisão vale (#984).
  await demo.cena("A revisão vale", "A foto revisada não cai a cada pedido");
  await demo.ir(`/mural/${inep}`, "Se alguém pedir de novo a retirada da mesma foto...");
  await page.locator("figure.capa summary").click();
  await demo.digitar(page.locator("figure.capa textarea"), "Pedido repetido para tirar a foto do ar.", "...o pedido é registrado.");
  await demo.clicar(page.locator("figure.capa button[type=submit]"), "Envia.");
  await expect(page.locator("p.msg")).toContainText("já revisou");
  await expect(page.locator("figure.capa")).toHaveCount(1);
  await demo.destacar(page.locator("p.msg"), "Mas a foto já revisada segue no ar. A escola e a secretaria veem o pedido.", 2.5);
  await demo.ir(`/gestor/painel?inep=${inep}`, "No alto do painel, a diretora é avisada.");
  const pedidoNovo = page.getByTestId("resposta-item").filter({ hasText: "pedido novo" });
  await demo.destacar(pedidoNovo, "Uma foto já revisada recebeu um pedido novo.", 2);
  await demo.clicar(pedidoNovo.getByRole("link", { name: "Ver o pedido" }), "Ela clica em Ver o pedido.");
  const aviso = page.getByTestId("mural-imagens-pendentes");
  await expect(aviso).toBeVisible();
  await demo.destacar(aviso, "Um pedido novo sobre uma foto já revisada.", 2);
  const fila = page.getByTestId("mural-capa-fila");
  await demo.clicar(aviso.getByRole("button", { name: "Ver a foto da escola" }), "Ela vai até a foto.");
  await demo.destacar(fila, "Lê o motivo. A foto é só a fachada.", 2);
  await demo.clicar(fila.getByRole("button", { name: "Manter a foto" }), "E mantém a foto.");
  await expect(fila).toHaveCount(0);
  await demo.pausa(1);
});
