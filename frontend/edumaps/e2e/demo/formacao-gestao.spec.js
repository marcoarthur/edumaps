// e2e/demo/formacao-gestao.spec.js
//
// Demo (#993, rodada PD): a diretora acha onde fazer a formação em gestão, a
// partir do cartão do Censo; a secretaria cadastra a formação da rede, que
// só as escolas dela veem. Dados fictícios do seed (backend/script/e2e_demo.pl).
import { test, expect } from "./lib/demo.js";

test("formacao-gestao @demo", async ({ demo, page }) => {
  const { inep, escola, token, token_rede } = demo.seed;
  demo.meta({
    titulo: "Formação em gestão: a diretora acha o curso; a rede cadastra o seu",
    descricao:
      "A partir do cartão do Censo, a diretora vê onde fazer a formação em gestão: as ofertas da rede, da UF e as nacionais, com a carga declarada, a fonte e a data da conferência. A secretaria cadastra a formação da rede, que só as escolas dela veem. Sem ranking.",
    funcionalidade: "Painel do gestor: a trilha de formação em gestão",
    publicos: ["gestor", "secretaria"],
  });
  const entrarComo = async (t, papel) => {
    await page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);
  };

  // Cena 1 — Do Censo à trilha.
  await demo.cena("Onde faço as 80 horas?", `${escola} (dados fictícios)`);
  await demo.ir(`/gestor/painel?inep=${inep}`, "A diretora abre o painel da escola.");
  // #1010: a seção da gestão no Censo começa recolhida
  const secaoGestao = page.getByTestId("secao-gestao");
  await secaoGestao.scrollIntoViewIfNeeded();
  await demo.clicar(secaoGestao.getByRole("button", { name: "A gestão da escola no Censo" }), "Ela abre a seção da gestão da escola no Censo.");
  const trilha = page.getByTestId("gestao-censo-trilha");
  await trilha.scrollIntoViewIfNeeded();
  await demo.destacar(page.getByTestId("gestao-censo-itens").getByTestId("gestao-censo-linha").first(),
    "O Censo registrou que a escola não tem a formação em gestão de 80 horas ou mais.", 3);
  await demo.destacar(trilha, "O cartão leva à trilha de formação.", 2);
  await trilha.click();
  await expect(page.getByTestId("formacao-aviso")).toBeVisible();
  await demo.destacar(page.getByTestId("formacao-aviso"),
    "As ofertas apontam o site oficial. A carga é a declarada pela oferta, e a ordem não é ranking.", 3.5);

  // Cena 2 — As ofertas.
  await demo.cena("As ofertas", "A UF e o nacional, com a fonte e a data");
  const itens = page.getByTestId("formacao-item");
  await expect(itens).toHaveCount(3);
  await demo.destacar(itens.nth(1), "Uma oferta nacional: gratuita, a distância, com 80 horas declaradas.", 3);
  await demo.destacar(itens.nth(0).getByTestId("formacao-antiga"),
    "Esta foi conferida há mais de seis meses: o aviso pede para conferir se ainda há turmas.", 3.5);
  demo.nota("A ordem vem do servidor: a rede, a UF, o nacional e o nome.");

  // Cena 3 — A secretaria cadastra a formação da rede.
  await demo.cena("A rede cadastra a sua formação", "Secretaria de Vila Esperança");
  await entrarComo(token_rede, "rede");
  await demo.ir("/rede/formacoes", "A técnica da secretaria abre as formações em gestão da rede.");
  const secao = page.getByTestId("rede-formacoes");
  await secao.scrollIntoViewIfNeeded();
  const form = secao.getByRole("form", { name: "Cadastrar formação" });
  await demo.destacar(form, "A rede cadastra a formação que oferece às diretoras: só as escolas da rede veem.", 3);
  await form.getByLabel("Nome da formação").fill("Formação de diretoras de Vila Esperança");
  await form.getByLabel("Quem oferece").fill("Secretaria Municipal de Educação");
  await form.getByLabel("Link oficial da oferta").fill("https://exemplo.test/demo-993/rede");
  await form.getByLabel("Carga horária declarada (h)").fill("120");
  await form.getByLabel("Modalidade").selectOption("hibrida");
  await form.getByLabel("Fonte (onde foi conferida)").fill("Edital da secretaria (exemplo fictício)");
  await form.getByLabel(/Observação/).fill("Turma de março; inscrição pela secretaria");
  await demo.pausa(1);
  await form.getByRole("button", { name: "Cadastrar formação" }).click();
  await expect(secao.getByRole("status")).toContainText("as escolas da rede veem");
  await demo.destacar(secao.getByTestId("formacao-item").first(), "A formação da rede entra no topo da lista, com a fonte e a data.", 3);
  // #1003 (GM-06): a rede indica uma oferta nacional às escolas.
  const nacional = secao.getByTestId("formacao-item").filter({ hasText: "Curso de gestão escolar (exemplo)" });
  await nacional.scrollIntoViewIfNeeded();
  await demo.destacar(nacional.getByTestId("formacao-indicar"),
    "A rede também pode indicar uma oferta nacional às escolas. Indicar não diz que o curso conta para a carreira.", 3.5);
  await nacional.getByRole("checkbox", { name: /A rede indica Curso de gestão escolar/ }).check();
  await expect(secao.getByRole("status")).toContainText("a sua rede indica");
  await demo.destacar(nacional.getByTestId("formacao-indicar"), "A indicação fica com a data.", 2.5);

  // Cena 4 — A diretora vê a da rede primeiro.
  await demo.cena("A diretora vê a formação da rede", "Primeiro a rede, depois a UF e o nacional");
  await entrarComo(token, "gestor");
  await demo.ir("/gestor/formacao", "A diretora volta à trilha.");
  const primeira = page.getByTestId("formacao-item").first();
  await expect(primeira).toContainText("da sua rede");
  await demo.destacar(primeira, "A formação da rede aparece primeiro, com 120 horas declaradas e a turma de março.", 3.5);
  const indicada = page.getByTestId("formacao-indicada").first();
  await indicada.scrollIntoViewIfNeeded();
  await demo.destacar(indicada, "E vê qual curso nacional a rede indica, desde quando.", 3);
  await demo.destacar(page.getByTestId("formacao-indicada-nota"), "A nota lembra: é o que a secretaria declarou, não uma regra de carreira.", 3);
  await demo.pausa(1);
});
