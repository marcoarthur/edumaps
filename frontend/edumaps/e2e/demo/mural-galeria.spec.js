// e2e/demo/mural-galeria.spec.js
//
// Demo (#981): a diretora põe imagens na galeria do Mural. Uma fica ligada à
// ação do plano (o cantinho de leitura pronto) e aparece nela, com a data; a
// outra vai à galeria da página. As imagens são desenhos fictícios gerados no
// próprio navegador (sem pessoas).
import { test, expect } from "./lib/demo.js";

// Desenhos fictícios, sem pessoas: o cantinho de leitura e a horta.
function desenhar(qual) {
  const c = document.createElement("canvas");
  c.width = 1600;
  c.height = 1200;
  const g = c.getContext("2d");
  if (qual === "cantinho") {
    g.fillStyle = "#f6e7c8";
    g.fillRect(0, 0, 1600, 1200);
    g.fillStyle = "#b5835a";
    g.fillRect(0, 900, 1600, 300);
    g.fillStyle = "#8b5a2b";
    g.fillRect(200, 250, 700, 620);
    const cores = ["#e63946", "#457b9d", "#2a9d8f", "#e9c46a", "#f4a261", "#6d597a"];
    for (let p = 0; p < 3; p++) {
      g.fillStyle = "#6b4423";
      g.fillRect(200, 440 + p * 200, 700, 16);
      for (let i = 0; i < 12; i++) {
        g.fillStyle = cores[(i + p) % cores.length];
        g.fillRect(220 + i * 55, 300 + p * 200, 42, 140);
      }
    }
    for (const [x, cor] of [[1050, "#e76f51"], [1300, "#2a9d8f"]]) {
      g.fillStyle = cor;
      g.beginPath();
      g.ellipse(x, 960, 130, 60, 0, 0, Math.PI * 2);
      g.fill();
    }
    g.fillStyle = "#ffffff";
    g.fillRect(1000, 200, 460, 110);
    g.fillStyle = "#1f2937";
    g.font = "bold 52px sans-serif";
    g.textAlign = "center";
    g.fillText("CANTINHO DE LEITURA", 1230, 275);
  } else {
    g.fillStyle = "#cfe8ff";
    g.fillRect(0, 0, 1600, 500);
    g.fillStyle = "#7a5230";
    g.fillRect(0, 500, 1600, 700);
    for (let r = 0; r < 4; r++) {
      g.fillStyle = "#5b3a1e";
      g.fillRect(80, 560 + r * 160, 1440, 110);
      for (let i = 0; i < 14; i++) {
        g.fillStyle = r % 2 ? "#3a9d23" : "#6cc04a";
        g.beginPath();
        g.arc(140 + i * 100, 600 + r * 160, 38, 0, Math.PI * 2);
        g.fill();
      }
    }
    g.strokeStyle = "#c9a227";
    g.lineWidth = 14;
    for (let x = 40; x < 1600; x += 90) {
      g.beginPath();
      g.moveTo(x, 520);
      g.lineTo(x, 380);
      g.stroke();
    }
  }
  return c.toDataURL("image/jpeg", 0.9).split(",")[1];
}

test("mural-galeria @demo", async ({ demo, page }) => {
  const { inep, escola } = demo.seed;
  demo.meta({
    titulo: "Mural Público: a galeria de imagens da escola",
    descricao:
      "A diretora põe imagens na galeria do Mural, sem pessoas. Uma fica ligada à ação do plano e aparece junto dela, com a data: o registro do que foi feito. A outra vai à galeria da página.",
    funcionalidade: "Mural Público da Escola: a galeria",
    publicos: ["gestor", "família", "conselho"],
  });

  // Cena 1 — A galeria e a regra.
  await demo.cena("A galeria da escola", `${escola} (dados fictícios)`);
  await demo.ir("/gestor/mural", "A diretora abre o Mural da escola, pelo painel do gestor.");
  const cartao = page.getByTestId("mural-galeria");
  await cartao.scrollIntoViewIfNeeded();
  await demo.destacar(page.getByTestId("mural-galeria-regra"), "Até doze imagens, sem pessoas identificáveis: os espaços, a obra pronta, a horta.", 3);

  // Cena 2 — Uma imagem ligada à ação.
  await demo.cena("Ligar a imagem à ação", "A imagem como registro do que foi feito");
  const cantinho = await page.evaluate(desenhar, "cantinho");
  await demo.destacar(page.getByTestId("mural-galeria-escolher"), "Ela escolhe a foto do cantinho de leitura pronto.", 1);
  await page.getByTestId("mural-galeria-arquivo").setInputFiles({ name: "cantinho.jpg", mimeType: "image/jpeg", buffer: Buffer.from(cantinho, "base64") });
  await expect(cartao.getByText(/Reduzida para/)).toBeVisible();
  const alt = page.getByTestId("mural-galeria-alt");
  await demo.digitar(alt, "Cantinho de leitura inaugurado pelo prefeito Mário Lopes.", "Ela descreve a foto citando o prefeito...");
  const sel = page.getByTestId("mural-galeria-entrada");
  const opcao = await sel.locator("option", { hasText: /cantinho de leitura/i }).getAttribute("value");
  await sel.selectOption(opcao);
  await demo.destacar(sel, "Liga a imagem à ação do plano que já está no Mural.", 2);
  await page.getByTestId("mural-galeria-data").fill("2025-09-20");
  await demo.destacar(page.getByTestId("mural-galeria-data"), "E informa a data da foto.", 1.5);
  await demo.clicar(page.getByTestId("mural-galeria-declaracao"), "Marca a declaração: sem pessoas e sem promoção pessoal.");
  await demo.clicar(page.getByTestId("mural-galeria-publicar"), "Publica na galeria.");
  const erro = cartao.getByRole("alert");
  await expect(erro).toContainText("Não cite autoridades");
  await demo.destacar(erro, "O EduMaps recusa: citar a autoridade na foto da escola é promoção pessoal, vedada pela Constituição.", 3.5);
  await alt.fill("");
  await demo.digitar(alt, "Estante colorida com livros e duas almofadas no cantinho de leitura do pátio.", "Ela descreve o lugar, não quem inaugurou.");
  await demo.clicar(page.getByTestId("mural-galeria-publicar"), "E publica.");
  const itens = page.getByTestId("mural-galeria-item");
  await expect(itens).toHaveCount(1);
  await demo.destacar(itens.first(), "A imagem aparece ligada à ação.", 2);

  // Cena 3 — Uma imagem na galeria da página.
  await demo.cena("Uma imagem na galeria", "Sem ligar a uma publicação");
  await page.getByTestId("mural-galeria-form").locator("summary").click();
  await expect(page.getByTestId("mural-galeria-alt")).toBeVisible();
  const horta = await page.evaluate(desenhar, "horta");
  await page.getByTestId("mural-galeria-arquivo").setInputFiles({ name: "horta.jpg", mimeType: "image/jpeg", buffer: Buffer.from(horta, "base64") });
  await expect(cartao.getByText(/Reduzida para/)).toBeVisible();
  await demo.digitar(page.getByTestId("mural-galeria-alt"), "Canteiros da horta da escola, com as mudas e a cerca de bambu.", "Agora a horta, sem ligar a nenhuma publicação.");
  await page.getByTestId("mural-galeria-declaracao").check();
  await demo.clicar(page.getByTestId("mural-galeria-publicar"), "Publica.");
  await expect(itens).toHaveCount(2);
  await demo.clicar(page.getByRole("button", { name: /^Subir "Canteiros/ }), "Ela põe a horta em primeiro lugar.");
  await expect(itens.first()).toContainText("Canteiros");

  // Cena 4 — A página pública.
  await demo.cena("A página pública", "Como a família vê");
  await demo.ir(`/mural/${inep}`, "Na página pública do Mural...");
  const gal = page.locator("section.galeria-escola");
  await expect(gal).toBeVisible();
  await demo.destacar(gal, "a horta está na galeria da escola.", 2.5);
  await expect(gal.locator("p.selo")).toHaveText("Dado autodeclarado pela gestão da escola");
  await demo.destacar(gal.locator("p.selo"), "Com o selo: a imagem e a descrição são declaradas pela escola.", 2);
  const naAcao = page.locator("article figure[data-imagem]");
  await expect(naAcao).toHaveCount(1);
  await naAcao.scrollIntoViewIfNeeded();
  await demo.destacar(naAcao, "E a foto do cantinho aparece dentro da ação do plano: o registro do que foi feito.", 2.5);
  const data = naAcao.locator("span.data-foto");
  await expect(data).toContainText("foto de 20/09/2025, informada pela escola");
  await demo.destacar(data, "A data é a que a escola informou.", 2);
  demo.nota("Cada imagem tem o pedido de retirada, como a foto da escola.");
  await demo.destacar(naAcao.locator("summary"), "Cada imagem pode ter a retirada pedida por qualquer pessoa, como a foto da escola.", 2);
  await demo.pausa(1);
});
