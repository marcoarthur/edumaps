// e2e/demo/autoavaliacao-indique.spec.js
//
// Demo (#1033, #1046): a autoavaliação da escola pelo Indique. A diretora
// registra o que a comunidade decidiu (a cor de três indicadores, um
// problema encaminhado à secretaria e a prioridade da plenária) e conclui;
// o painel mostra as cores ano a ano. A secretaria vê o retrato da rede, sem
// nome de escola, e os problemas que as escolas encaminharam. Dados
// fictícios do seed.
import { test, expect } from "./lib/demo.js";

test("autoavaliacao-indique @demo", async ({ demo, page }) => {
  const { token_rede } = demo.seed;
  const ano = new Date().getFullYear();
  demo.meta({
    titulo: "A autoavaliação da escola pelo Indique, e o retrato da rede",
    descricao:
      "A diretora registra a autoavaliação que a comunidade fez pelo Indique: a cor de cada indicador, o problema que não depende só da escola e a prioridade. O painel mostra as cores ano a ano; a secretaria vê o retrato da rede, sem nome de escola.",
    funcionalidade: "A autoavaliação da escola (Indique)",
    publicos: ["gestor", "secretaria", "conselho"],
  });
  const entrarComo = (t, papel) =>
    page.evaluate(([tk, p]) => {
      localStorage.setItem("edumaps_gestor_token", tk);
      localStorage.setItem("edumaps_sessao_papel", p);
    }, [t, papel]);

  // Cena 1 — O registro do ano.
  await demo.cena("O que a comunidade decidiu", "Escola Municipal Ipê Amarelo (dados fictícios)");
  await demo.ir("/gestor/autoavaliacao", "A diretora abre a autoavaliação da escola.");
  await demo.destacar(page.getByRole("button", { name: /Como fazer a autoavaliação/ }), "O roteiro do Indique: a comunidade discute em grupos, dá uma cor a cada indicador e decide as prioridades.", 3);
  await demo.clicar(page.getByTestId("autoavaliacao-registrar"), `Ela registra a autoavaliação de ${ano}.`);
  await expect(page.getByTestId("gestor-autoavaliacao-editar")).toBeVisible();
  await demo.digitar(page.getByTestId("aa-coordenacao"), "O Conselho Escolar", "Quem coordenou.");
  await demo.digitar(page.getByTestId("aa-part-familias"), "22", "E quantas pessoas vieram, por segmento: só números, sem nomes.");
  await demo.clicar(page.getByRole("button", { name: /^7\. Ambiente físico escolar/ }), "Ela abre a dimensão do ambiente físico.");
  await demo.clicar(page.getByTestId("cor-7-1-vermelho"), "A suficiência do ambiente físico ficou vermelha.");
  await demo.clicar(page.getByTestId("enc-7-1"), "Não depende só da escola: ela encaminha à secretaria.");
  await demo.digitar(page.getByTestId("prob-7-1"), "Falta uma sala para a biblioteca; a obra depende da prefeitura.", "E escreve o problema, como a secretaria vai ler.");
  await page.getByTestId("cor-7-2-amarelo").check();
  await demo.clicar(page.getByTestId("cor-7-3-verde"), "A qualidade ficou amarela, e o aproveitamento do espaço, verde.");
  await demo.clicar(page.getByTestId("aa-prioridade-nova"), "A plenária decidiu uma prioridade.");
  const pr = page.getByTestId("aa-prioridade").first();
  await demo.digitar(pr.getByTestId("aa-prioridade-problema"), "Organizar um espaço de leitura enquanto a sala não sai", "Ela escreve a prioridade.");
  await pr.getByTestId("aa-prioridade-dimensao").selectOption("7");
  await demo.clicar(page.getByTestId("aa-concluir"), `E conclui a autoavaliação de ${ano}.`);
  await expect(page.getByTestId("autoavaliacao-concluida")).toBeVisible();
  await demo.destacar(page.getByTestId("autoavaliacao-concluida"), "O registro fica só para leitura; para mudar, ela reabre.", 2);

  // Cena 2 — O painel ano a ano.
  await demo.cena("O painel da escola", "As cores de um ano para o outro");
  await demo.ir("/gestor/autoavaliacao", "No painel da escola, as cores ano a ano.");
  const painel = page.getByTestId("autoavaliacao-painel");
  await expect(painel).toContainText(String(ano));
  await demo.destacar(painel.getByRole("row", { name: /7\.1 Suficiência/ }),
    `Na suficiência do ambiente físico, o vermelho de ${ano} ao lado da cor de ${ano - 1}. Cada cor vem também com uma forma, para quem é daltônico.`, 3.5);
  await demo.destacar(page.getByTestId("autoavaliacao-imprimir"), "Ela pode imprimir e expor na escola.", 1.5);

  // Cena 3 — A rede.
  await demo.cena("O retrato da rede", "Sem nome de escola");
  await entrarComo(token_rede, "rede");
  await demo.ir("/rede/autoavaliacao", "Na secretaria, a autoavaliação das escolas da rede.");
  await demo.destacar(page.getByTestId("resposta"), "Cinco escolas concluíram a autoavaliação deste ano.", 2.5);
  await demo.clicar(page.getByRole("button", { name: /^7\. Ambiente físico escolar/ }), "A técnica abre a dimensão do ambiente físico.");
  await demo.destacar(page.getByTestId("rede-aa-dimensao").filter({ hasText: "Suficiência" }),
    "Quantas escolas deram cada cor a cada indicador. Não há nota, média nem ordem de escolas.", 3.5);
  const enc = page.getByTestId("rede-aa-encaminhados");
  await expect(enc.getByTestId("rede-aa-encaminhado")).toHaveCount(2);
  await demo.destacar(enc, "E os problemas que as escolas decidiram encaminhar à secretaria: esses vêm com o nome da escola.", 3.5);
  demo.nota("O retrato da rede só aparece com ao menos 5 escolas que concluíram; abaixo disso, a tela diz quantas faltam.");
  await demo.pausa(1);
});
