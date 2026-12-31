// e2e/demo/rede-equipe.spec.js
//
// Demo (#1116, rodada BP, BP-01): "onde a pessoa está lotada?" e "quem da
// equipe trabalha também em outra escola?". A secretaria busca pelo nome
// dentro da rede e vê a equipe de cada escola; a diretora vê a equipe da
// escola dela, por função e vínculo. Os nomes ficam nas contas; sem CPF e
// sem contato. Dados e nomes fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("rede-equipe @demo", async ({ demo, page }) => {
  const { token_gestor } = demo.seed;
  demo.meta({
    titulo: "A equipe da escola e da rede, pela folha",
    descricao:
      "A secretaria acha onde cada pessoa está na folha do SIOPE e vê os efetivos ao lado do PNE. A diretora vê a equipe por função e vínculo. Em público, só as contagens. Os nomes ficam nas contas, sem CPF e sem contato.",
    funcionalidade: "A equipe da escola e da rede",
    publicos: ["secretaria", "gestor"],
  });
  const entrarComo = (t, papel) =>
    page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);

  // Cena 1 — A rede.
  await demo.cena("Onde está cada pessoa da rede?", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede", "A técnica da secretaria abre o painel da rede.");
  await demo.clicar(page.getByTestId("link-rede-equipe"), "E abre a equipe das escolas.");
  const frase = page.getByTestId("resposta-frase");
  await expect(frase).toContainText("põe a equipe em 2 escolas; 1 pessoa está em duas escolas ou mais e 2 estão só no total da Secretaria");
  await demo.destacar(frase, "A folha de dezembro põe a equipe em duas escolas. Uma pessoa está nas duas, e duas estão só na Secretaria, sem escola.", 4);
  const efetivos = page.getByTestId("resposta-item").first();
  await expect(efetivos).toContainText("88,2% do magistério é efetivo na folha (a referência do PNE é 90%)");
  await demo.destacar(efetivos, "Oitenta e oito por cento do magistério é efetivo, perto da referência de noventa do Plano Nacional de Educação. Nos não docentes, quarenta por cento, abaixo da referência de cinquenta.", 5);

  await demo.digitar(page.getByTestId("rede-equipe-termo"), "bruno", "Ela procura o Bruno pelo nome.");
  await demo.clicar(page.getByRole("button", { name: "Buscar" }), "E busca.");
  const pessoa = page.getByTestId("rede-equipe-pessoa");
  await expect(pessoa).toHaveCount(1);
  await expect(pessoa).toContainText("Escola Municipal Ipê Amarelo e Escola Municipal Jatobá");
  await demo.destacar(pessoa, "Bruno está nas duas escolas: temporário numa, efetivo na outra.", 3.5);

  await demo.clicar(page.getByRole("button", { name: /A equipe de cada escola/ }), "Ela abre a equipe de cada escola.");
  await expect(page.getByTestId("rede-equipe-escola")).toHaveCount(2);
  await demo.destacar(page.getByTestId("rede-equipe-escola").first(), "A Ipê Amarelo tem catorze pessoas, e quase três em cada dez são temporárias.", 3.5);

  // Cena 2 — A escola.
  await demo.cena("Quem está na equipe da escola?", "Escola Municipal Ipê Amarelo");
  await entrarComo(token_gestor, "gestor");
  await demo.ir("/gestor/equipe", "A diretora abre a equipe da escola.");
  await expect(page.getByTestId("resposta-frase")).toContainText("14 pessoas na escola: 12 no magistério, 1 como auxiliar e 1 no apoio");
  await demo.destacar(page.getByTestId("resposta"), "Catorze pessoas: doze no magistério, uma auxiliar e uma no apoio. A parte de temporários vem ao lado da rede.", 4);
  await demo.destacar(page.getByTestId("equipe-outra-pessoa"), "E o Bruno também está na Escola Jatobá, para combinar horários e substituições.", 3.5);
  await demo.destacar(page.getByTestId("equipe-como"), "O CPF não é mostrado, e os nomes ficam só na conta da escola e na da rede.", 3);

  // Cena 3 — Em público, só as contagens (#1122).
  await demo.cena("E em público?", "O painel e a folha da escola, sem login");
  await page.evaluate(() => { localStorage.removeItem("edumaps_gestor_token"); localStorage.removeItem("edumaps_sessao_papel"); });
  // #1137 (PE-01): a linha da equipe no painel público leva à folha do mês
  await demo.ir("/escola/panel?inep=60974001", "Qualquer pessoa abre o painel público da escola.");
  const linha = page.getByTestId("painel-equipe");
  await expect(linha).toContainText("da equipe é temporária");
  await demo.destacar(linha, "Logo abaixo da frase do alto, a equipe numa linha: as pessoas na folha e a parte temporária ao lado da rede.", 4);
  await demo.clicar(page.getByTestId("painel-equipe-link"), "O link abre a folha da escola no mesmo mês.");
  await expect(page).toHaveURL(/escola\/payroll\?inep=60974001&date=12-2025/);
  const quadro = page.getByTestId("equipe-publica");
  await expect(quadro).toContainText("1 pessoa está também em outra escola da rede.");
  await demo.destacar(quadro, "No alto, a equipe em contagens: as funções, a parte de temporários ao lado da rede e quantos estão em outra escola. Sem a lista de nomes no resumo.", 4.5);
  await demo.pausa(1);
});
