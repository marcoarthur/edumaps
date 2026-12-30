// e2e/demo/rede-acumulo.spec.js
//
// Demo (#1117, rodada BP, BP-02): "quem da folha da rede tem a carga somada
// acima de 60 h, ou está na folha de outro município?". A secretaria confere
// o indício de acúmulo da folha do SIOPE antes do próximo envio; a mesma
// pessoa em duas linhas (uma por fonte) conta uma vez. Em público, só as
// contagens; os nomes, só na conta da rede. Dados e nomes fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("rede-acumulo @demo", async ({ demo, page }) => {
  demo.meta({
    titulo: "O indício de acúmulo na folha da rede",
    descricao:
      "A secretaria vê quem da folha da rede tem a carga somada acima de 60 horas ou está na folha de outro município, para conferir antes do próximo envio ao SIOPE. É indício, não irregularidade. Em público, só as contagens; os nomes ficam na conta da rede, sem CPF.",
    funcionalidade: "A equipe da escola e da rede",
    publicos: ["secretaria"],
  });

  await demo.cena("Quem tem indício de acúmulo?", "Secretaria de Vila Esperança (dados fictícios)");
  await demo.ir("/rede", "A técnica da secretaria abre o painel da rede.");
  await demo.clicar(page.getByTestId("link-rede-acumulo"), "E abre o indício de acúmulo na folha.");
  const frase = page.getByTestId("resposta-frase");
  await expect(frase).toContainText("3 dos 20 profissionais da folha");
  await demo.destacar(frase, "Em dezembro de 2025, três dos vinte profissionais da folha têm indício de acúmulo.", 3);
  await demo.destacar(page.getByTestId("resposta").getByRole("listitem").first(), "Dois com a carga somada acima de sessenta horas.", 2.5);

  const pessoas = page.getByTestId("rede-acumulo-pessoa");
  await expect(pessoas).toHaveCount(3);
  await demo.destacar(pessoas.filter({ hasText: "CARLA MODELO" }),
    "Carla soma noventa horas: setenta na rede e vinte em Lagoa Serena, outro município.", 4);
  await demo.destacar(pessoas.filter({ hasText: "BRUNO EXEMPLO" }), "Bruno tem setenta horas em duas escolas da rede.", 3);
  await demo.destacar(pessoas.filter({ hasText: "DANIEL TESTE" }), "Daniel tem quarenta horas, mas está também na folha de Lagoa Serena.", 3);
  await expect(pessoas.filter({ hasText: "ANA FICTÍCIA" })).toHaveCount(0);
  demo.nota("Ana aparece duas vezes na folha, uma linha por fonte de recurso: conta uma vez, com quarenta horas, e fica fora.");

  // #1151 (RB-01): a lista sai em CSV para o RH conferir
  const botao = page.getByTestId("rede-acumulo-csv");
  await demo.destacar(botao, "A lista sai numa planilha, para o RH conferir antes do próximo envio ao SIOPE: as mesmas colunas da tela, sem CPF.", 3.5);
  const [arquivo] = await Promise.all([page.waitForEvent("download"), botao.click()]);
  expect(arquivo.suggestedFilename()).toBe("acumulo-vila-esperanca-zz-2025-12.csv");
  demo.acao("Baixa a lista em CSV.");

  await demo.destacar(page.getByTestId("rede-acumulo-aviso"),
    "É indício, não irregularidade: o CPF mascarado mais o nome pode coincidir, e dois cargos de professor são permitidos.", 4);
  await demo.destacar(page.getByTestId("rede-acumulo-como"),
    "Os nomes ficam só na conta da rede. Em público, a comparação das redes da UF mostra apenas as contagens.", 3.5);
  await demo.pausa(1);
});
