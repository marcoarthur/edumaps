// e2e/demo/escola-fora-de-funcionamento.spec.js
//
// Demo (#1081, BU-01): a escola paralisada ou extinta. A sugestão do nome na
// busca diz a situação no Censo, e o perfil dela mostra a situação, o último
// Censo em que funcionou e o último IDEB, em vez de "Escola não encontrada".
// Dados fictícios do seed (Escola Municipal Sabiá-Laranjeira, UF "ZZ").
import { test, expect } from "./lib/demo.js";

test("escola-fora-de-funcionamento @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "A escola paralisada: a situação na busca e no perfil",
    descricao:
      "O conselheiro procura uma escola que parou de funcionar: a sugestão do nome diz que ela está paralisada no Censo, e o perfil mostra a situação, o último Censo em que funcionou e o último IDEB.",
    funcionalidade: "Perfil analítico da escola",
    publicos: ["controle", "academia", "terceiro setor"],
  });

  // Cena 1 — A sugestão na busca.
  await demo.cena("A busca de escolas", "Escola Municipal Sabiá-Laranjeira (dados fictícios)");
  await demo.ir("/escola/search", "O conselheiro procura, pelo nome, uma escola que deixou de funcionar.");
  const campo = page.getByLabel("Nome da Escola");
  await campo.pressSequentially("Sabiá-Laranjeira", { delay: 60 });
  const marca = page.getByTestId("sugestao-situacao").first();
  await expect(marca).toContainText("paralisada no Censo de 2025");
  await demo.destacar(marca, "A sugestão diz que ela está paralisada no Censo de 2025. A lista de resultados mostra só as escolas em funcionamento.", 3);

  // Cena 2 — O perfil da escola paralisada.
  await demo.cena("O perfil da escola", "A situação, em vez de 'não encontrada'");
  await demo.ir("/escola/perfil?inep=60974090", "No perfil da escola:");
  const frase = page.getByTestId("situacao-frase");
  await expect(frase).toContainText("paralisada no Censo Escolar de 2025");
  await demo.destacar(frase, "O perfil diz a situação dela no Censo mais recente.", 3);
  await demo.destacar(page.getByTestId("situacao-ultimo-censo"), "O último Censo em que funcionou: 2023.", 2);
  await demo.destacar(page.getByTestId("situacao-ultimo-ideb"), "E o último IDEB: 5,1 em 2023, nos anos iniciais.", 3);
  await demo.destacar(page.getByRole("link", { name: /painel da escola/i }),
    "Sem as comparações do perfil, que são as das escolas em funcionamento; o histórico continua no painel.", 3);
  demo.nota("Um INEP que não está no Censo diz isso: \"Escola não encontrada no Censo Escolar\".");
  await demo.pausa(1);
});
