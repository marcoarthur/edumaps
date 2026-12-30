// e2e/demo/rede-conferencia-censo.spec.js
//
// Demo (#1030): "quais escolas da rede mudaram muito no Censo?". A secretaria
// vê as escolas com mudança forte de uma edição para a outra, com o motivo;
// a diretora confere a folha da escola antes do Educacenso. O EduMaps mostra
// o que o INEP publicou e não recebe correção. Dados fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("rede-conferencia-censo @demo", async ({ demo, page }) => {
  const { token_gestor } = demo.seed;
  demo.meta({
    titulo: "A conferência do Censo: as escolas que mudaram muito",
    descricao:
      "A secretaria vê quais escolas da rede tiveram mudança forte no Censo de um ano para o outro (matrícula que caiu, etapa que zerou, item essencial que sumiu), e a diretora confere a folha da escola antes do Educacenso. O EduMaps mostra o que o INEP publicou; quem declara é a escola.",
    funcionalidade: "A conferência do Censo",
    publicos: ["secretaria", "gestor"],
  });
  const entrarComo = (t, papel) =>
    page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);

  // Cena 1 — A rede.
  await demo.cena("Quais escolas mudaram muito?", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede/censo", "A técnica da secretaria abre a conferência do Censo da rede.");
  const frase = page.getByTestId("resposta-frase");
  await expect(frase).toContainText("1 de 2 escolas da rede teve mudança forte de 2024 para 2025");
  await demo.destacar(frase, "Uma das duas escolas da rede teve mudança forte de 2024 para 2025.", 2.5);
  const escola = page.getByTestId("cc-rede-escola").filter({ hasText: "Ipê Amarelo" });
  await demo.destacar(escola, "Na Escola Municipal Ipê Amarelo, a matrícula caiu, a pré-escola zerou e a internet sumiu.", 3.5);
  await demo.destacar(page.getByTestId("cc-rede-nota"),
    "A mudança pode ser real: a lista serve para a escola conferir antes do Educacenso. Quem declara é a escola.", 3);

  // Cena 2 — A escola confere.
  await demo.cena("A escola confere a sua folha", "Escola Municipal Ipê Amarelo");
  await entrarComo(token_gestor, "gestor");
  await demo.ir("/gestor/censo", "A diretora abre a conferência do Censo da escola.");
  await demo.destacar(page.getByTestId("resposta"), "A folha resume o que conferir.", 2);
  const mat = page.getByTestId("conferencia-matriculas");
  await expect(mat).toBeVisible();
  await demo.destacar(mat.getByTestId("conferencia-linha").filter({ hasText: "Total da educação básica" }),
    "De 312 para 240 matrículas: menos 72 alunos.", 2.5);
  await demo.destacar(mat.getByTestId("conferencia-linha").filter({ hasText: "Pré-escola" }), "E a pré-escola, que tinha 40, ficou sem matrícula.", 2.5);
  await demo.clicar(page.getByRole("button", { name: /^Infraestrutura/ }), "Ela abre a infraestrutura.");
  const infra = page.getByTestId("conferencia-infra");
  await expect(infra).toBeVisible();
  await demo.destacar(infra.getByTestId("conferencia-item").filter({ hasText: /^Internet/ }).first(), "Na infraestrutura, a internet aparece como perdida.", 2.5);
  await demo.destacar(page.getByTestId("conferencia-imprimir"), "Ela pode imprimir a folha para conferir com a secretaria escolar.", 2);
  demo.nota("O EduMaps não recebe correção do Censo: a correção é no Educacenso, pela escola.");
  await demo.pausa(1);
});
