// e2e/demo/rede-canais.spec.js
//
// Demo (#1032): o WhatsApp da rede. A rede cadastra a própria conta da Meta
// (o token fica cifrado e não volta à tela), com os modelos aprovados; as
// escolas enviam por modelo, e a rede vê o gasto por mês e por escola. Só
// telas: a conta do seed é fictícia, o vídeo não testa a conexão e nada é
// enviado. Dados fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("rede-canais @demo", async ({ demo, page }) => {
  const { token_gestor } = demo.seed;
  demo.meta({
    titulo: "O WhatsApp da rede: a conta, os modelos e o gasto por escola",
    descricao:
      "A secretaria liga o WhatsApp da rede com a própria conta da Meta: o token fica guardado e não aparece, os modelos aprovados ficam à vista e o gasto sai por mês e por escola. A escola escreve o envio pelo modelo e vê como a mensagem fica.",
    funcionalidade: "O WhatsApp da rede nas listas da escola",
    publicos: ["secretaria", "gestor"],
  });
  const entrarComo = (t, papel) =>
    page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);

  // Cena 1 — A conta da rede.
  await demo.cena("O WhatsApp da rede", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede/whatsapp", "A técnica da secretaria abre o WhatsApp da rede.");
  await demo.destacar(page.getByTestId("resposta"), "O WhatsApp está ligado para as escolas da rede.", 2.5);
  await demo.destacar(page.getByTestId("wa-numero"), "As mensagens saem do número da própria rede.", 2);
  await demo.clicar(page.getByRole("button", { name: /A conta da Meta/ }), "Ela abre a conta da Meta.");
  await expect(page.getByTestId("wa-token")).toHaveAttribute("placeholder", /Guardado/);
  await demo.destacar(page.getByTestId("wa-token"), "O token fica guardado, cifrado, e nunca volta para a tela.", 2.5);
  await demo.destacar(page.getByTestId("wa-modelo").first(), "Os modelos de mensagem aprovados pela Meta: a convocação de reunião, o aviso de pesquisa e o lembrete de prazo.", 3);
  demo.nota("A conta do vídeo é fictícia: o vídeo não testa a conexão nem liga o envio.");

  // Cena 2 — O gasto.
  await demo.cena("O gasto", "Por mês e por escola");
  const gasto = page.getByTestId("wa-gasto");
  await demo.destacar(gasto, "O gasto estimado: as mensagens cobradas em cada mês. A fatura é a da Meta.", 2.5);
  await demo.clicar(gasto.locator("summary").first(), "Ela abre o mês para ver por escola.");
  await demo.destacar(gasto.locator("details").first(), "Quantas mensagens cada escola mandou no mês.", 2.5);

  // Cena 3 — A escola escreve pelo modelo.
  await demo.cena("A escola escreve pelo modelo", "Escola Municipal Ipê Amarelo");
  await entrarComo(token_gestor, "gestor");
  await demo.ir("/gestor/envios", "Na escola, a diretora abre os envios.");
  await demo.clicar(page.getByRole("button", { name: "+ Novo envio" }), "Ela começa um envio novo.");
  await page.getByTestId("envio-canal").selectOption("whatsapp");
  await demo.destacar(page.getByTestId("envio-canal"), "E escolhe enviar pelo WhatsApp da rede.", 2);
  await page.getByTestId("envio-modelo").selectOption("reuniao");
  await demo.destacar(page.getByTestId("envio-modelo"), "A mensagem segue um modelo aprovado: a convocação de reunião.", 2);
  await demo.digitar(page.getByLabel("Campo 1"), "conselho escolar", "Ela completa os campos do modelo.");
  await demo.digitar(page.getByLabel("Campo 2"), "quinta-feira, às 19h", "O dia e a hora.");
  await expect(page.getByTestId("envio-modelo-previa")).toContainText("conselho escolar");
  await demo.destacar(page.getByTestId("envio-modelo-previa"), "E vê como a mensagem fica, com o nome da escola e o link para sair da lista.", 3);
  demo.nota("O vídeo para antes de escolher a lista e confirmar: nada é enviado.");
  await demo.pausa(1);
});
